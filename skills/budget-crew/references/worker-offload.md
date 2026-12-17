# Architect Blueprint → Worker Batch Offload

## Trigger
Mechanical repetitive edits (`>= 4` similar files swapping APIs/styles, bulk boilerplate, bulk unit tests, bulk `tsc`/`lint` formatting fixes), or multi-repo batch commits, heavy `pre-commit`/`husky` error cleanup, and long PR description drafting.

## Model Routing
- Use the cost-effective lightweight `Worker / Verifier` model from `SKILL.md` (resolved via `auto` or pinned, illustrative: `DeepSeek-V4.1-Flash-Local`).
- Strictly follow `SKILL.md` model validation and orchestration rules (`delegate_task` for cross-provider; native subagent for same provider with no extra options).

## Steps
1. **Architect (Main) Reads 1–2 Samples & Completes 1 Reference Edit**
   - Inspect only **1–2** representative files and implement **1** reference file cleanly.
   - Produce a blueprint (**`<= 20 lines` for text rules and file list only**; attach the exact `git diff -U3` of the reference file below or via a `/tmp/` path—**NEVER truncate the sample diff**):
     - Exact target file paths
     - Transformation rules and edge-case constraints
     - Full reference `git diff -U3` (inline below or file path)
     - Batch verification command (e.g., `pnpm tsc --noEmit` or targeted test command)
2. **Dispatch Worker for Bulk Execution & Verification**
   - Pass **only** the blueprint to the Worker (**NEVER dump main conversation history**).
   - Worker applies edits across remaining files and runs the verification command; allow **at most 1 automated fix retry** on failure. If caused by missing environment, contract mismatch, or an incompatible pattern, immediately return `BLOCKED` to Main (keep command output truncated).
3. **Compact Return & Architect Spot-Check**
   - Worker returns only: `Modified Files`, `Verification Summary`, and `Exceptions / Incompatible Files (if any)`.
   - Main spot-checks **1–2** key files via `git diff -U3`, then enters Phase 2.

## Multi-Repo Commit & PR Drafting Rules
- **Do Not Offload Trivial Single-Repo Commits**: Plain single-repo commits (without noisy hook failures) stay in the main thread—booting a child agent costs more tokens than running one `git commit` command.
- **When to Offload**: When committing across multiple independent Git repos, resolving noisy `pre-commit`/`husky` lint/format errors, or drafting long PR descriptions from large diffs, dispatch a Worker to inspect `git status` and diffs per repo, fix formatting/lint only, generate conventional commit messages (leverage local `caveman-commit` if installed), commit per repo, and return only `repo | commit SHA | summary` or PR draft text.
- **Guardrails**: Operate serially within each repo; **NEVER** alter business logic during commit phase (return `BLOCKED` on non-formatting failures or conflicts); **NEVER run `git push` unless explicitly requested by the user**.

## Prohibitions
- **NEVER** have the main model loop through `read_file`/`edit_file` across many repetitive files.
- **NEVER** let the Worker invent architectural workarounds for non-matching files—report them verbatim to Main.
