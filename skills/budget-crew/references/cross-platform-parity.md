# Cross-Platform Parity, Visual Screenshot Sync & Bridge Triage

## Trigger
Multi-platform adaptations (H5 / WeChat Mini Program / HarmonyOS / Android / iOS / RN), cross-platform UI alignment, or JS ↔ native host bridge (JSB / hybrid container) failures.

---

## 1. Multi-Platform Parity & Matrix Regression
1. **Zero-Build Static Sweep (Run First)**
   - After editing shared code, inspect the diff for unguarded Web-only APIs (`window`, `document`, `localStorage` without env guards like `TARO_ENV`).
   - Check sibling platform-suffix files (`*.h5.*`, `*.weapp.*`, `*.harmony.*`, `*.rn.*`) for missed updates.
2. **Parallel Multi-Carrier Matrix (Write-Isolated)**
   - Split multi-platform builds and smoke tests across lightweight `Verifier` subagents while **strictly enforcing single writer per checkout** (serialize shared consumer builds or isolate via `isolation:"worktree"` / separate output dirs).
   - **Only non-core single-carrier `BLOCKED` avoids halting**: Record missing env/device on non-core carriers, complete remaining carriers, and report a `PARTIAL` matrix (`Carrier | PASS/FAIL/BLOCKED | Evidence or last 20 lines`). **If all carriers or the sole core carrier is `BLOCKED`, halt globally for user intervention.**

---

## 2. Visual UI Parity (Fix All Deviations From Screenshots in 1 Pass)
- Dispatch `Verifier` to capture screenshots on target platforms into `/tmp/` or session scratch.
- Main thread **inspects screenshots directly to list every visual deviation** (flex direction defaults, `rpx/px` scaling, safe-area insets, text truncation, scroll bleed, `z-index` stacking) and fixes all at once—no blind pixel guessing over multiple builds.

---

## 3. JS ↔ Native Bridge Triage Before Coding
- For JSB / hybrid container bugs, inspect payload contracts (cross-OS type mismatches like Android `String` vs iOS `Number`, callback names, host version) and capture **1** minimal bridge log first.
- Explicitly attribute whether the root cause lives in **frontend JS** or **native host** before editing; if native-side, report with evidence—never add blind frontend hacks.

## Prohibitions
- **NEVER** change shared code for one platform without scanning sibling platforms.
- **Screenshots Required**: Visual checks on HarmonyOS/Native/H5 **MUST** rely on real screenshots or explicit manual sign-off—never treat clean `hilog` or build logs as visual proof.
- **NEVER** edit frontend logic blindly before attributing bridge ownership.
