# Evidence-First Debugging & Log Distiller

## Trigger
Unknown root cause, intermittent or cross-layer bugs, or build/CI/device error logs exceeding **30 lines**.

---

## 1. Evidence-First Debugging
1. **Read-Only Localization**
   - For **2–3 known files**, start locally with `rg` or `.codegraph/` (`codegraph_explore`).
   - Dispatch `caveman-explore` or native read-only `research` subagent **only** when scope is unknown across many files—require **`file:line` + 1-line summary only**.
2. **Form Top-2 Hypotheses & Minimal Falsification**
   - Narrow to the **Top-2 most likely root-cause hypotheses**.
   - Pick the **cheapest falsification check** (read targeted call path, add **1** precise temporary log, or run a minimal repro command).
3. **No Business Edits Before Hard Evidence**
   - **NEVER** modify production business logic until a concrete stack trace, invalid state value, or repro confirms the cause (preventing guess-build-fail loops).
   - Remove all diagnostic logs once fixed.

---

## 2. Log Distiller Rules
> Rule: When build, `tsc`, Metro, Gradle, CI, or device logs exceed **30 lines**, the main thread **MUST NOT** read them in full.

1. **CLI Filtering First**
   - Extract the first errors in shell first:
     `... 2>&1 | rg -n "error TS|FAIL|Exception|Error:|fatal" | head -n 30`
2. **Delegate Large Logs to Lightweight Model**
   - When full context is required, redirect output to `/tmp/` or session scratch (**NEVER inside Git working trees**).
   - Dispatch a lightweight model from the `Worker / Verifier` slot (illustrative: `DeepSeek-V4.1-Flash-Local`) to read the log and return **only**:
     - **Root-cause summary (`<= 3 lines`)**
     - **First failing location (`file:line`)**
     - **Core stack trace (`<= 10 lines`)**
