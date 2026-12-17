**[简体中文](README.zh-CN.md) | English**

# Agent Skills

A curated collection of standalone, token-efficient coding agent skills maintained by **Sammy Feng**, organized for multi-skill distribution via [skills.sh](https://skills.sh) (`npx skills add`) and local symlink reuse.

---

## Skills Index

| Skill | Summary | Docs | Install Flag |
| :--- | :--- | :--- | :--- |
| [budget-crew](skills/budget-crew/SKILL.md) | Token-saving multi-agent workflow: lean main session, blueprint-to-Worker batch offload, micro-TDD, log distillation, dual blind review, and 7 verification carriers. | [README](skills/budget-crew/README.md) · [中文](skills/budget-crew/README.zh-CN.md) | `--skill budget-crew` |

---

## Installation

### Via Skills CLI
```bash
# List all skills in this repository
npx skills add sammyfeng0530/agent-skills --list

# Install a specific skill
npx skills add sammyfeng0530/agent-skills --skill budget-crew

# Install all skills at once
npx skills add sammyfeng0530/agent-skills --all
```

### Local Symlink (Recommended for Multi-Project Development)
Clone this repository once outside your business projects and symlink only the skills you need:
```bash
ln -s /path/to/agent-skills/skills/budget-crew /path/to/your-project/.agents/skills/budget-crew
```

---

## Repository Structure & Conventions

```text
agent-skills/
├── .gitignore
├── LICENSE                            # MIT License — Sammy Feng
├── README.md                          # English showcase & skills index
├── README.zh-CN.md                    # Chinese showcase & skills index
├── scripts/
│   └── validate-skills.sh             # Validates frontmatter, self-contained links & hygiene
└── skills/
    └── budget-crew/
        ├── README.md                  # Skill English guide
        ├── README.zh-CN.md            # Skill Chinese guide
        ├── SKILL.md                   # Required entry point (frontmatter + compact kernel)
        └── references/                # Optional on-demand playbooks
```

### Conventions for Adding New Skills
1. **One folder per skill**: Place every new skill under `skills/<skill-name>/` with a `SKILL.md` entry point.
2. **Matching `name`**: YAML frontmatter `name` in `SKILL.md` must match the folder name (`<skill-name>`), with a clear bilingual or high-signal `description`.
3. **100% self-contained**: Every skill folder must work when installed alone via `--skill <name>`. Never reference shared files outside `skills/<skill-name>/` (no `../` escaping).
4. **Validate before committing**:
   ```bash
   ./scripts/validate-skills.sh
   ```

---

## License

[MIT](LICENSE) © 2026 Sammy Feng
