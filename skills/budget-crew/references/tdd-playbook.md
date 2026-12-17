# Micro-TDD Playbook

## Trigger
Pure logic, algorithms, state transitions, utilities, or regression bugs stably reproducible via unit tests.

## Goal
Avoid expensive "edit code → slow app bundle / device deploy → fail → guess again" cycles by compressing logic validation into a fast single-file/single-case local unit-test loop (seconds to minutes) before entering Phase 2.

## Steps
1. **Write Minimal Failing Test (Red)**
   - Reuse the repo's existing test framework (Jest, Vitest, etc.) to write a **10–30 line** minimal reproduction test.
   - **NEVER** bootstrap a new test framework or write heavy UI/environment mock suites.
2. **Run Single Target & Confirm Red**
   - Execute only the target test file or single case (e.g., `npx jest <test-file> -t "<case>"`), truncating output to the failing assertion block.
   - Confirm the test fails for the expected reason before touching production code.
3. **Apply Minimal Fix Until Green**
   - Main thread edits only the minimal code needed to satisfy the test.
   - Re-run that single test to confirm green, plus focused `lint` / `typecheck`.
4. **Proceed to Phase 2**
   - Prepare the change manifest and proceed to [verify-carriers.md](verify-carriers.md) for review and verification.

## Prohibitions
- **NEVER** rewrite unrelated existing tests just to pad coverage.
- **NEVER** skip confirming the failing baseline test. If a bug cannot be reproduced in 10–30 lines of unit tests (e.g., native layout glitches, OS permission behavior), exit this playbook immediately and follow standard flow or [diagnose-first.md](diagnose-first.md).
