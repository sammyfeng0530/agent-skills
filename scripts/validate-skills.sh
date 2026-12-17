#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

python3 - "$REPO_ROOT" <<'PY'
import os
import re
import sys

repo_root = os.path.realpath(sys.argv[1])
skills_dir = os.path.join(repo_root, "skills")
errors = []

if not os.path.isdir(skills_dir):
    print(f"ERROR: Missing skills/ directory at {skills_dir}", file=sys.stderr)
    sys.exit(1)

def strip_fences(text: str) -> str:
    return re.sub(r"```.*?```", "", text, flags=re.DOTALL)

def iter_md_links(text: str):
    cleaned = strip_fences(text)
    for m in re.finditer(r"(?<!!)\[[^\]]*\]\(([^)]+)\)", cleaned):
        raw = m.group(1).strip()
        if not raw or raw.startswith(("http://", "https://", "mailto:", "#")):
            continue
        target = raw.split("#", 1)[0].split("?", 1)[0].strip()
        if target:
            yield target

def parse_frontmatter(md_text: str):
    m = re.match(r"\A---\r?\n(.*?)\r?\n---(?:\r?\n|\Z)", md_text, flags=re.DOTALL)
    if not m:
        return None
    data = {}
    for line in m.group(1).splitlines():
        if ":" in line and not line.lstrip().startswith("#"):
            k, v = line.split(":", 1)
            data[k.strip()] = v.strip().strip('"').strip("'")
    return data

skill_names = sorted(
    d for d in os.listdir(skills_dir)
    if os.path.isdir(os.path.join(skills_dir, d)) and not d.startswith(".")
)

if not skill_names:
    errors.append("No skill directories found under skills/.")

for skill in skill_names:
    skill_root = os.path.realpath(os.path.join(skills_dir, skill))
    skill_md = os.path.join(skill_root, "SKILL.md")
    if not os.path.isfile(skill_md):
        errors.append(f"[{skill}] Missing SKILL.md")
        continue

    with open(skill_md, "r", encoding="utf-8") as f:
        text = f.read()

    fm = parse_frontmatter(text)
    if fm is None:
        errors.append(f"[{skill}] SKILL.md missing valid YAML frontmatter (--- ... ---)")
    else:
        if fm.get("name") != skill:
            errors.append(f"[{skill}] frontmatter name={fm.get('name')!r} does not match folder name {skill!r}")
        if not fm.get("description"):
            errors.append(f"[{skill}] frontmatter description is empty")

    # Enforce strict self-containment inside SKILL.md and references/*.md
    skill_docs = [skill_md]
    refs_dir = os.path.join(skill_root, "references")
    if os.path.isdir(refs_dir):
        for fname in sorted(os.listdir(refs_dir)):
            if fname.endswith(".md"):
                skill_docs.append(os.path.join(refs_dir, fname))

    for doc in skill_docs:
        with open(doc, "r", encoding="utf-8") as f:
            doc_text = f.read()
        doc_dir = os.path.dirname(doc)
        rel_doc = os.path.relpath(doc, repo_root)
        for link in iter_md_links(doc_text):
            if link.startswith("/") or link == ".." or link.startswith("../") or "/../" in link:
                errors.append(f"[{skill}] {rel_doc} contains disallowed cross-dir/abs link: {link}")
                continue
            resolved = os.path.realpath(os.path.join(doc_dir, link))
            if not (resolved == skill_root or resolved.startswith(skill_root + os.sep)):
                errors.append(f"[{skill}] {rel_doc} link escapes skill folder: {link}")
            elif not os.path.exists(resolved):
                errors.append(f"[{skill}] {rel_doc} broken link: {link}")

    # Validate relative links in skill README*.md
    for readme_name in ("README.md", "README.zh-CN.md"):
        readme_path = os.path.join(skill_root, readme_name)
        if os.path.isfile(readme_path):
            with open(readme_path, "r", encoding="utf-8") as f:
                rtext = f.read()
            rel_readme = os.path.relpath(readme_path, repo_root)
            for link in iter_md_links(rtext):
                resolved = os.path.realpath(os.path.join(skill_root, link))
                if not os.path.exists(resolved):
                    errors.append(f"[{skill}] {rel_readme} broken link: {link}")

# Validate root README*.md links
for readme_name in ("README.md", "README.zh-CN.md"):
    readme_path = os.path.join(repo_root, readme_name)
    if os.path.isfile(readme_path):
        with open(readme_path, "r", encoding="utf-8") as f:
            rtext = f.read()
        for link in iter_md_links(rtext):
            resolved = os.path.realpath(os.path.join(repo_root, link))
            if not (resolved == repo_root or resolved.startswith(repo_root + os.sep)):
                errors.append(f"[root] {readme_name} link escapes repo: {link}")
            elif not os.path.exists(resolved):
                errors.append(f"[root] {readme_name} broken link: {link}")

# Generic sensitive-info scan (home dirs, RFC1918 private IPs, common key/token prefixes)
# Plus optional gitignored local blocklist (.skill-blocklist.local, 1 keyword per line).
generic_regexes = [
    ("local home path", re.compile(r"(?:/Users/|/home/|C:\\Users\\)[A-Za-z0-9._-]+")),
    ("private LAN IP", re.compile(r"\b(?:10\.\d{1,3}|192\.168|172\.(?:1[6-9]|2\d|3[01]))\.\d{1,3}\.\d{1,3}\b")),
    ("credential/key marker", re.compile(r"(?:-----BEGIN [A-Z ]*PRIVATE KEY-----|AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,})")),
]

local_blocklist = []
blocklist_path = os.path.join(repo_root, ".skill-blocklist.local")
if os.path.isfile(blocklist_path):
    with open(blocklist_path, "r", encoding="utf-8") as bf:
        for line in bf:
            kw = line.strip()
            if kw and not kw.startswith("#"):
                local_blocklist.append(kw)

self_rel = os.path.join("scripts", "validate-skills.sh")
for root, dirs, files in os.walk(repo_root):
    dirs[:] = [d for d in dirs if d != ".git"]
    for fname in files:
        fpath = os.path.join(root, fname)
        rel_path = os.path.relpath(fpath, repo_root)
        if rel_path in (self_rel, ".skill-blocklist.local"):
            continue
        try:
            with open(fpath, "r", encoding="utf-8") as f:
                content = f.read()
        except UnicodeDecodeError:
            continue
        for label, rx in generic_regexes:
            if rx.search(content):
                errors.append(f"[hygiene] {rel_path} contains potential {label}")
        low = content.lower()
        for kw in local_blocklist:
            if kw.lower() in low:
                errors.append(f"[hygiene] {rel_path} matches local blocklist keyword")

if errors:
    print("Skill validation FAILED:", file=sys.stderr)
    for err in errors:
        print(f"  - {err}", file=sys.stderr)
    sys.exit(1)

print(f"OK: validated {len(skill_names)} skill(s): {', '.join(skill_names)}")
PY
