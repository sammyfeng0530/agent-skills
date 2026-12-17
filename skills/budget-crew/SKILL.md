---
name: budget-crew
description: Token-saving multi-agent workflow: keep the main thread lean on scoping and core edits while delegating bulk edits, log distillation, dual cross-model review, and multi-platform checks on demand. Trigger for feature dev, bugfix, refactor, TDD, npm package probes, cross-platform checks. 省 Token 多 Agent 工作流：写业务、修 Bug、重构、TDD、批量改码、看长报错、跨端联调、npm 包编译联调时用；纯问答、只读调研、改文档或极小单行改动跳过。
---

# Budget Crew

## Core Rules
1. **Language & Main-Session Separation**: Always reply, format findings, and write final receipts in **the user's prompt language**. Main thread handles scoping, design, core patches, and fast local checks (`lint` / `typecheck` / focused tests). **NEVER** run slow builds, device/browser debugging, full long-log reading, or sign off `PASS` on Tier M/L changes (whether written by main thread or Worker) without independent review (quick self-checks, inspecting Verifier screenshots for UI fixes, and adjudicating external findings are allowed).
2. **Zero Mandatory Deps + Optional Synergy**: Works standalone. If installed locally, leverage `caveman-explore`, `caveman-review`, `caveman-commit`, or `.codegraph/`.
3. **Cross-Client Mapping**: In T3 Code, follow `orchestrator_capabilities`, `delegate_task`, `device_*`, and `preview_*`; in other clients (Claude Code, Codex, Cursor, etc.), map cleanly to native subagent, device, and browser tools.
4. **Token, Context & Write-Isolation Discipline**:
   - Batch `read_file` calls concurrently for known files; use surgical `edit_file` (never full-file rewrites for small edits).
   - Review inputs **MUST** include `git status --porcelain` + `git diff HEAD -U3` + untracked new file list/contents (or equivalent patch), grouped per repository.
   - Filter command output via `rg` / `head -n 30` for the first error (add `tail -n 30` only if needed); write full logs and screenshots to `/tmp/` or scratch (**NEVER** inside Git working trees).
   - **Single writer per checkout**: Read-only reviews and log distillation may run in parallel; concurrent build/install/link/cache-clear Verifiers **MUST** use `isolation:"worktree"`, separate copies, or run serially.
5. **Orchestration Rules**:
   - Call `orchestrator_capabilities` **once** per main thread (re-call only on error or provider switch).
   - Use native subagents for same provider with no extra options; use `delegate_task` for cross-provider, pinned models, options, or separate worktrees.
   - Every re-review or re-check **MUST** spawn a new `delegate_task` (never `t3_thread_send`). Only confirmed `Minor` fixes (typos/comments/style) may be patched directly by the main thread without re-check; `Critical` / `Important` / `FAIL` fixes **MUST** be re-checked by a new `delegate_task`.

---

## Model Slots (`Pinned` & `auto`)

> Model names in parentheses below are **illustrative only—NEVER copy them as Pinned**. Always use `orchestrator_capabilities` to resolve actual available models.

- **Main**: Current thread model (illustrative: `gemini-4-hydrogen`)
- **Reviewer-1 (Spec & Architecture)**: `auto` (or pinned, illustrative: `gemini-4-neon`)
- **Reviewer-2 (Edge Cases & Vulnerabilities, heterogeneous)**: `auto` (or pinned, illustrative: `GPT-6.3 Astra`)
- **Worker / Verifier (Bulk Edits, Logs & Checks)**: `auto` (or pinned, illustrative: `DeepSeek-V4.1-Flash-Local`)

**Routing**:
- **Pinned** (explicit in prompt or slot): Validate via `orchestrator_capabilities` (`canRunChildTask: true` and no auth/disabled `constraints`). If unavailable, report why and list available options—**NEVER swap silently**.
- **`auto`**: Pick strong reasoning for R1, cross-provider heterogeneous model for R2, cost-effective lightweight model for Worker/Verifier. If only one provider is available, downgrade explicitly as **same-provider dual-perspective review** (never label as heterogeneous dual-model review). Announce chosen models briefly before dispatch and report actual `provider / model` in the receipt.

---

## On-Demand Playbook Router (`read_file` ONLY when triggered; NEVER pre-read)

| Trigger | Playbook | Core Token-Saving Strategy |
| :--- | :--- | :--- |
| Pure logic, algorithms, state flows, unit-reproducible bugs | [tdd-playbook.md](references/tdd-playbook.md) | Write 10–30 line failing unit test first; verify locally before review |
| ≥4 similar files, bulk tests/lint, multi-repo commits/PRs | [worker-offload.md](references/worker-offload.md) | Main writes 1 sample + blueprint; Worker executes in bulk or commits per repo |
| Unknown root cause, intermittent bugs, or >30-line logs | [diagnose-first.md](references/diagnose-first.md) | Verify top-2 hypotheses with hard evidence first; distill logs via light model |
| Multi-file refactors, splitting files, extracting modules | [safe-refactor.md](references/safe-refactor.md) | Lock baseline → separate structural moves from logic changes in two steps |
| npm packages, compiler plugins, shared SDK app debugging | [npm-package-probe.md](references/npm-package-probe.md) | Unlink safely & probe in `node_modules` → port to source → build/link check |
| Cross-platform parity, UI screenshot checks, JSB bridges | [cross-platform-parity.md](references/cross-platform-parity.md) | Zero-build guard/suffix scan + isolated matrix + 1-pass screenshot UI fixes |
| Preparing Phase 1 manifest or entering Phase 2 | [verify-carriers.md](references/verify-carriers.md) | Blind review split + 7 verifier carriers + manifest/verdict templates |

---

## Tiering & Scheduling

| Tier | Criteria | Review & Verification Scope | Scheduling |
| :--- | :--- | :--- | :--- |
| **S** | ≤20 lines low-risk / types-only / docs | Main self-check only (at most 1 light review, no Verifier) | — |
| **M** | Standard feature / single-module bugfix | Default 1 review (prefer R2; add R1 on API/arch changes); Verifier for affected carriers only when UI/device/SDK regression or requested | By speed & write isolation |
| **L** | Core path / cross-platform / refactor / full sign-off | R1 + R2 blind review + all affected applicable Verifier carriers | By speed & write isolation |

- **Fast checks** (H5/browser HMR, quick unit tests): Reviews + **single-writer** Verifier may run in parallel; multi-target writes/installs/links **MUST** use `isolation:"worktree"` or run serially.
- **Slow builds** (Android/iOS/HarmonyOS native or slow mini-program builds): **2-stage serial** (pass review first, then run Verifier builds) to avoid wasted rebuilds.

---

## 3-Phase Execution

### Phase 1: Locate, Implement & Self-Check
1. **Locate**: For 2–3 known files, use local `rg` / `CodeGraph` first; spawn `caveman-explore` or native read-only `research` subagent only when scope is unknown across many files (return `file:line` + 1-line summary only).
2. **Implement**: Read and follow any matching `references/*.md` playbook; run concise local checks and strip debug artifacts.
3. **Manifest**: Read [verify-carriers.md](references/verify-carriers.md) and prepare a per-repo change manifest (`status` + `diff HEAD` + untracked files + verification path).

### Phase 2: Blind Review & Verification
- Follow the **S/M/L matrix** and **affected carriers** in [verify-carriers.md](references/verify-carriers.md) to dispatch Reviewer(s) and Verifier(s).

### Phase 3: Adjudicate, Close Loop & Report
1. **Adjudicate**: Confirmed `Critical` issues (whether consensus or unilateral) **MUST block and be fixed**; unilateral `Important` or false positives may be rejected only with source/repro counter-evidence; disputed `Critical` findings are settled by Verifier repro or a new `delegate_task` review; `Minor` never blocks.
2. **Close**: `PASS` = all applicable carriers passed and zero unresolved `Critical`/`Important` (`Minor` notes allowed). If non-core single carrier(s) hit `BLOCKED` with no `FAIL`/unresolved `Critical`/`Important`, report **`PARTIAL`** (never `PASS`); halt globally only when **all or the sole core carrier** is `BLOCKED`. On `FAIL` or unresolved `Critical`/`Important` fixes, re-run **only affected gates** via new `delegate_task` (main thread may fix confirmed `Minor` directly).
3. **Circuit Breaker & Hygiene**: Cap automated fix loops at **2 rounds**; stop and hand evidence to user if round 2 fails. Suggest `/compact` if round 2 grows long.
4. **Compact Receipt**: Deliver `Status (PASS / PARTIAL)` + `Modified Files` + `Actual provider/model per role` + `Review & Carrier Verdicts (with single-carrier BLOCKED reasons)` + `Accepted Findings` + `Screenshot / Artifact Paths & Checksums`.
