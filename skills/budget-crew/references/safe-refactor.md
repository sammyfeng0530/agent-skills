# Baseline Lock + Two-Step Refactor

## Trigger
Multi-file refactoring, splitting large files, extracting shared modules, or reorganizing directories/exports.

## Goal
Never mix large mechanical moves/renames with core business-logic edits in one giant diff—which inflates reviewer tokens, hides real bugs, and triggers costly full re-reviews.

## Steps
1. **Step 0: Lock Baseline**
   - Before editing, dispatch a lightweight subagent (`Worker / Verifier` slot) to run existing unit tests, typechecks, or builds on the target module. Record pass/fail counts **and exact pre-existing failure signatures (failing test names / error summaries)** with truncated output.
2. **Step 1: Pure Structural Refactor (Zero Behavior Change)**
   - Perform only extractions, file splits, moves, renames, or export cleanup. **NEVER alter business logic or conditionals in this step.**
   - Re-run baseline checks and verify the **failure set matches Step 0 with zero new failures** (compare before/after counts & failure signatures), then complete self-check or quick sanity review.
3. **Step 2: Pure Logic Change (Minimal Diff)**
   - On top of the clean structure, apply only the target feature or bugfix logic changes.
   - Enter Phase 2 with the resulting minimal `git diff -U3`, selecting single or dual review per `SKILL.md`'s S/M/L matrix.

## Prohibitions
- **NEVER** mix large formatting/file-moves with core business-logic edits in the same diff.
- **NEVER** skip Step 0 baseline verification before changing behavior.
