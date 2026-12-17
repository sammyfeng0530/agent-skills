# npm Package Hot Probe & Build-Link Re-Verification

## Trigger
Developing or debugging npm packages, compiler plugins (Webpack / Vite / Babel / SWC / Taro plugins), or shared SDKs that require iterative build verification inside consumer apps.

## Goal
Compress the slow `edit source → build pkg → link → build app → tweak → rebuild pkg` cycle into: **fast `node_modules` probe → clean port to source repo → formal build & link verification**.

## Steps
1. **Version Alignment & Store Protection (Mandatory)**
   - Verify the consumer app's `node_modules/<pkg>/package.json` version matches your local source repo branch.
   - Before editing any file in `node_modules`, check if it is a symlink or hardlink (e.g., `test -L <file>` or `stat` link count `> 1`). If linked, **copy to break the link and back up the original first**—**NEVER corrupt a shared `pnpm` global store**.
2. **Hot Probe in `node_modules`**
   - Iterate quickly in the consumer app's unlinked `node_modules` copy and run app builds (truncated output) until compiled output matches expectations.
3. **Port Verified Logic Back to Source Repo**
   - Port the clean logic to original source files (TS / plugin source)—**NEVER paste transpiled/minified `dist` code into source repos**.
   - Restore the consumer app's temporary `node_modules` files/backups.
4. **Cross-Review + Isolated Formal Build & Link Verification**
   - **Write Isolation (Mandatory)**: Only **1 writer per checkout** at a time. Parallel verification **MUST** use `isolation:"worktree"` or independent app copies; **NEVER** modify `node_modules`, `link`, or clear caches concurrently in a shared checkout.
   - **Review Scope**: Reviewers inspect **only** the clean source repo (`git status --porcelain` + `git diff HEAD -U3` + untracked files)—**NEVER** include temporary `node_modules` edits.
   - **Verifier Loop** (delegate slow build/link steps to Verifier):
     1. Build the source package cleanly.
     2. Attach it to the consumer app via `link` / `yalc` / path mount.
     3. **Clear consumer build caches** (e.g., `node_modules/.cache`, bundler caches), and **return the resolved `realpath` of the active linked package plus file/artifact checksum** (version strings alone are supplemental; missing path + checksum proof = **`BLOCKED`**) to prove nested duplicates or stale caches were bypassed.
     4. Run consumer build & runtime verification, then restore temporary `link` state if needed.

## Prohibitions
- **NEVER** edit `pnpm`-managed `node_modules` files before breaking hardlinks/symlinks.
- **NEVER** skip cache clearing, `realpath` + checksum verification, or secondary app verification.
- **NEVER** mix `node_modules` edits or build caches into review diffs.
