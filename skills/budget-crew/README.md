**[简体中文](README.zh-CN.md) | English**

# Budget Crew

> Keep the main session lean on core reasoning and surgical edits; offload heavy builds, long logs, bulk edits, blind cross-reviews, and device/browser checks to subagents on demand.

In everyday AI-assisted coding, context bloat and token burn rarely come from writing the core fix itself. They come from scanning dozens of files, reading giant build logs, making repetitive edits, self-reviewing, and running slow device or browser verification loops inside the main conversation.

`budget-crew` gives coding agents a practical, low-overhead multi-agent workflow: keep scoping, architecture, and core edits in the main thread while delegating mechanical work, log distillation, dual-perspective code review, and platform verification to isolated subagents.

---

## Highlights

- **Lean Main Context**: Long build/test logs, device operations, browser checks, and code reviews stay isolated inside subagent contexts; only structured verdicts return to the main thread.
- **Progressive Disclosure + Compact English Kernel**: [SKILL.md](SKILL.md) stays around 70–80 lines, and the 7 scenario playbooks in `references/` are read **only when triggered** (`0` tokens when unused). Replies, review comments, and final receipts always follow **the user's prompt language**.
- **Zero Mandatory Dependencies**: Works standalone out of the box. Automatically pairs with `caveman-explore`, `caveman-review`, `caveman-commit`, or `.codegraph/` if present locally.
- **Dynamic Model Routing (`auto` or `Pinned`)**: Defaults to `auto` by inspecting available providers/models at runtime; supports explicit model pinning (`Pinned`) with strict validation and zero silent swaps.
- **Cross-Client Ready**: Includes first-class orchestration, device, and browser rules for T3 Code, and cleanly maps to native subagent, simulator, and browser tools in Claude Code, Codex, Cursor, and other harnesses.
- **Tiered Gates & Bounded Loops**: Classifies work into **S / M / L** tiers so small changes do not trigger heavy pipelines, and caps automatic fix-and-recheck cycles at **2 rounds** before handing back to the user.

---

## On-Demand Playbooks (7 Scenarios)

| Scenario | Playbook | How It Saves Tokens |
| :--- | :--- | :--- |
| Pure logic, algorithms, or unit-reproducible bugs | [tdd-playbook.md](references/tdd-playbook.md) | Write a 10–30 line failing test first; iterate locally before review or slow device builds |
| ≥4 similar files, bulk unit tests, lint cleanup, multi-repo commits/PRs | [worker-offload.md](references/worker-offload.md) | Main model crafts 1 sample + ≤20-line blueprint; cheap Worker executes in bulk or commits per repo |
| Unknown root cause, intermittent bugs, or >30-line error logs | [diagnose-first.md](references/diagnose-first.md) | Gather concrete evidence before editing business code; distill giant logs via lightweight models |
| Multi-file refactors, splitting large files, extracting modules | [safe-refactor.md](references/safe-refactor.md) | Lock baseline first, then split pure structural moves from pure logic edits |
| Debugging npm packages, compiler plugins, or shared SDKs against apps | [npm-package-probe.md](references/npm-package-probe.md) | Safely break pnpm links, probe inside `node_modules`, port back to source, then verify via build/link + checksum |
| Cross-platform parity, UI screenshot checks, JSB / hybrid bridges | [cross-platform-parity.md](references/cross-platform-parity.md) | Zero-build env-guard & suffix scan, parallel multi-carrier matrix, 1-shot screenshot UI fixes, bridge attribution |
| Phase 1 change manifest & Phase 2 review / verification | [verify-carriers.md](references/verify-carriers.md) | Dual-perspective blind review rules, 7 verification carriers, and strict manifest/verdict templates |

**7 Verification Carriers**: iOS / Android Simulators, Physical Devices (`adb -s` / `xcrun devicectl`), Browsers (H5 / Web), Libraries / SDKs / CLI Regression, React Native (Metro), plus optional China cross-platform stacks (**WeChat Mini Program** & **HarmonyOS / `hdc`**).

---

## Repository Layout

This folder lives under `skills/budget-crew/` inside a multi-skill repository (and remains 100% self-contained when installed standalone via `--skill budget-crew`):

```text
budget-crew/
├── README.md                      # English guide (with Chinese guide link)
├── README.zh-CN.md                # Full Chinese guide
├── SKILL.md                       # Compact routing kernel (~80 lines, bilingual trigger description)
└── references/                    # On-demand scenario playbooks
    ├── tdd-playbook.md            # Micro-TDD loop
    ├── worker-offload.md          # Architect blueprint + Worker offload & multi-repo commits
    ├── diagnose-first.md          # Evidence-first debugging + log distiller
    ├── safe-refactor.md           # Baseline lock + two-step refactor
    ├── npm-package-probe.md       # node_modules probe + build/link verification
    ├── cross-platform-parity.md   # Cross-platform parity, UI screenshot sync & bridge triage
    └── verify-carriers.md         # Dual blind review + 7 verifier carriers & templates
```

---

## Installation & Setup

### 1. Install
- **Single project**: Symlink or copy `skills/budget-crew/` to `.agents/skills/budget-crew/` in your project.
- **Via Skills CLI** (from the multi-skill repository):
  ```bash
  npx skills add sammyfeng0530/agent-skills --skill budget-crew
  # Optional: --list (inspect skills) or --all (install all skills)
  ```

### 2. Optional Auto-Trigger Rule
Add a 2-line trigger in your repo's `AGENTS.md` (or `CLAUDE.md`) so pure Q&A stays zero-overhead while coding/bugfix tasks automatically invoke `budget-crew`:

```markdown
## Default Dev & Verification Workflow
When modifying business code, fixing bugs, refactoring, debugging npm builds, or running cross-platform checks, read and follow `.agents/skills/budget-crew/SKILL.md`. Skip for pure Q&A, read-only exploration, or doc edits.
```

---

## Prompt Examples

### Kickoff Prompts
- **Auto model selection**:
  > Follow `budget-crew` for this task: keep the main thread focused on locating and fixing the bug, and auto-route review and verification to available subagents. Start by investigating `<your issue>` in `apps/cart`.
- **Pin specific models for the session**:
  > Use `budget-crew` for this session: `gemini-4-neon` for Reviewer-1, `GPT-6.3 Astra` for Reviewer-2, and `DeepSeek-V4.1-Flash-Local` for Worker/Verifier (tell me if any is unavailable). Let's fix `<your issue>`.

### Scenario Prompts
- **Bugfix + Device / Simulator**:
  > Use `budget-crew` to fix the checkout button bug in `apps/cart`. Run cross-review and verify on the connected Android device (`serial: <id>`) or iOS simulator with screenshot proof.
- **Pure Logic Bug (Micro-TDD)**:
  > Use `budget-crew` to fix the coupon split precision bug in `packages/utils/price.ts`. Start with a minimal failing unit test via the TDD playbook before running review.
- **Bulk Repetitive Edits (Blueprint + Worker)**:
  > Use `budget-crew` to migrate legacy analytics calls across 12 components in `src/components/`. Fix 1 representative file, produce the blueprint, and delegate the remaining 11 + typecheck to a Worker.
- **Long Build / CI Failure (Evidence-First + Log Distiller)**:
  > Use `budget-crew` to diagnose the current build failure. Don't edit business code yet—have a lightweight subagent distill the full log into the root cause and first failing location, then verify the top 2 hypotheses.
- **npm Plugin / Package Probe**:
  > Use `budget-crew` to debug `@scope/build-plugin` in `examples/demo`. Safely unlink and probe inside `examples/demo/node_modules`, port the verified fix back to the plugin source repo, restore `node_modules`, and verify via formal build + link + cache clean + `realpath`/checksum proof.
- **Cross-Platform / UI Parity / Hybrid Bridge**:
  > Use `budget-crew` to fix the sticky header layout across H5 and WeChat Mini Program (or HarmonyOS). Check env guards and platform-suffix files in review, run affected verifiers, and align UI fixes in one pass from screenshots.

### Mid-Run Adjustments
- **Downgrade small changes**: `This is type-only—treat it as Tier S and skip Verifier.`
- **Upgrade critical paths**: `This touches core checkout—run Tier L with R1 + R2 blind review and all affected carriers.`
- **Handle non-core blocked carriers**: `If HarmonyOS is BLOCKED due to missing hardware, record it and finish H5 + Mini Program as PARTIAL.`

---

## Model Slots

[SKILL.md](SKILL.md) defines 4 role slots: **Main**, **Reviewer-1 (Spec & Architecture)**, **Reviewer-2 (Edge Cases & Vulnerabilities)**, and **Worker / Verifier**.
- **`auto` (default)**: Matches available authenticated models at runtime. If only one provider is available, downgrades explicitly as a **same-provider dual-perspective review** (never mislabeled as heterogeneous dual-model review).
- **`Pinned`**: Validates explicitly requested models first; if unavailable, reports the reason and lists available alternatives instead of silently switching.

> Model names shown in brackets in `SKILL.md` and `references/` are **illustrative only**—always rely on runtime capability discovery.

---

## Quality & Safety Guarantees

- **Single Writer Per Checkout**: Read-only reviews and log distillation run in parallel; concurrent builds, installs, or `npm link` checks use isolated worktrees/copies or run serially.
- **Honest Final Verdicts (`PASS | PARTIAL | FAIL | BLOCKED`)**: Non-core single-carrier blocks yield `PARTIAL` (never `PASS`); visual checks require real screenshots (never `hilog`/build logs); `npm link` verification requires `realpath` + file/artifact checksum proof.
- **Clean Working Trees**: Screenshots and temporary logs go exclusively to `/tmp/` or session scratch directories—never into Git repositories.
