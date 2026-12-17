# Dual Blind Review & Seven Verifier Carriers

> Read **before preparing the Phase 1 change manifest or entering Phase 2**.

---

## 1. Dual-Perspective Blind Review (Reviewer-1 & Reviewer-2)
- **Isolation**: Context-isolated, **mutually blind**, strictly **read-only** (never edit files; ignore `dist/`, `build/`, `node_modules/`).
- **Input Scope**: Provide **only** the change manifest, `git status --porcelain`, `git diff HEAD -U3`, untracked new files list/contents, and directly related callers—never dump main conversation history.
- **Complementary Focus** (both **MUST** block `Critical`):
  - **Reviewer-1 (Spec & Architecture)**: Requirements satisfied, state/call-chain coverage, API contract and cross-platform semantics intact.
  - **Reviewer-2 (Edge Cases & Cross-Platform Red Lines)**: Nulls/extreme inputs, async races/leaks, security/perf regressions, plus cross-platform red lines:
    - Unguarded Web APIs (`window`/`document`/`localStorage`) leaking to non-H5 targets;
    - Out-of-sync sibling suffix files (`*.h5.*`, `*.weapp.*`, `*.harmony.*`, `*.rn.*`);
    - Mini-program main-bundle bloat / static assets misplaced in main bundle / high-frequency large `setData`.
- **Output**: Match `caveman-review` style if enabled locally; otherwise strictly follow the Verdict template below with zero pleasantries.

---

## 2. Verifier Seven-Carrier Rules (Never Edit Production Source)

### 1. Per-Carrier Minimal Preflight
Verify **only** the prerequisites required by the target carrier (e.g., pure unit tests need no device; browsers need no `adb`). If a required prerequisite is missing, immediately return **`VERDICT: BLOCKED`** with the missing item (does not count toward fix rounds).

### 2. Carrier Execution
- **Carrier 1: iOS Simulator / Android Emulator**
  - In T3 Code: if Main ran `device_list`, pass `hostId` and `deviceId` in `task` and instruct child to use `device_open` and `device_screenshot`; **NEVER** write `simctl`, `idb`, `adb`, or `ssh` UI-driving steps into `task` (`adb`/`simctl` remain limited to install/port-forward/logs). Map to native simulator tooling in other clients.
- **Carrier 2: Physical Device**
  - Lock and pass unique `serial` / `UDID` (Android: `adb -s <serial>`; iOS real device: `xcrun devicectl` / Xcode targeted install & launch, returning `BLOCKED` if signing/toolchain is missing), then install, test target flow, and capture truncated logs (first error preferred).
- **Carrier 3: Browser (H5 / Web)**
  - **Enable ONLY when frontend/H5 verification is needed or requested by the user**—never open browsers for pure logic edits.
  - In T3 Code, use `preview_status` → `preview_open` with snapshot locators (prefer over coordinates); switch to Playwright/other browser tools only if `preview_*` is absent, unsupported, or fails twice (quote error). Map to available browser automation in other clients.
- **Carrier 4: Pure Library / SDK / Unit & CLI Regression**
  - For shared libraries/SDKs/UI kits, run full Jest/Vitest/build regressions inside the subagent and return only summary counts + failing snippets.
- **Carrier 5: React Native (RN / Metro)**
  - Preflight Metro port and dependencies; simulators follow Carrier 1 (`device_open` / `device_screenshot`), physical devices follow Carrier 2 (`serial` / `UDID`), with truncated build/Metro logs.
- **Carrier 6: WeChat Mini Program *(optional, for WeChat Mini Program stacks)***
  - Run the mini-program build command (truncated logs). If WeChat DevTools CLI / `miniprogram-automator` / MCP is configured locally, launch preview, navigate, and screenshot; otherwise report build/subpackage checks and state manual QR scan is required (**NEVER fabricate runtime pass**).
- **Carrier 7: HarmonyOS (`hdc`) *(optional, for HarmonyOS stacks)***
  - Preflight `hdc list targets` (lock unique `<target>`, use `hdc -t <target>`) and HarmonyOS build tools (`BLOCKED` if missing). Run build (truncated logs), install, and filter `hdc -t <target> hilog` by key tags. Screenshot if UI automation exists; **NEVER pass `hilog` alone as UI visual proof** (mark `BLOCKED` or request manual verification if visual check lacks screenshot automation).

### 3. Cleanup & Artifact Isolation
- Store all screenshots and temp logs in `/tmp/` or session scratch—**NEVER inside Git working trees**.
- Close temporary dev servers, opened browser tabs, and background processes before exiting.

---

## 3. Dispatch & Return Templates

**Change Manifest Template (per repo)**:
```text
Repos & Changes:
- <repo_path | branch/SHA | git status --porcelain + git diff HEAD -U3 + untracked files list/contents>
Intent: <1-2 sentences on change intent and blast radius>
Checks Done: <passing local static checks / unit tests>
Verify Target & Path: <carrier (+ hostId/deviceId or serial/UDID) + build/start command + steps & expected result>
```

**Verdict Return Template** (`PASS` = zero unresolved `Critical`/`Important`, `Minor` allowed; multi-carrier with non-core `BLOCKED` aggregates to `PARTIAL`, never `PASS`):
```text
VERDICT: PASS | FAIL | BLOCKED
Target/Evidence: <reviewed scope OR device/URL/artifact + screenshot path (npm link MUST include realpath + checksum)>
Findings / Error:
- [Critical|Important|Minor] <file:line> | <issue> | <1-line fix>   # Reviewer
- <If FAIL/BLOCKED: carrier/global missing item OR first error / last 20 lines + 1-line root cause>   # Verifier
```
