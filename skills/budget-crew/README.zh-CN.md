**简体中文 | [English](README.md)**

# Budget Crew

> 主会话专注核心开发，外围任务按需委派给子 Agent，降低 Token 消耗并保持上下文清晰。

在日常 AI 辅助开发与问题排查中，消耗大量 Token 且导致主会话上下文迅速膨胀的，往往不是核心代码编写本身，而是跨文件搜索、阅读大段编译报错、重复修改同类文件，以及打包、连接设备或操作浏览器等外围验证环节。

`budget-crew` 提供了一套轻量化、低消耗的多 Agent 协同工作流：将定位、决策与核心修改保留在主会话中，将批量改码、长日志提炼、交叉 Code Review 与多端验证按需拆分为独立子任务，在保证交付质量的同时有效控制上下文体积与模型成本。

---

## 核心特点

- **主会话上下文精简**：长日志读取、构建打包、设备或浏览器操作、代码审查均在隔离的子 Agent 中完成，主会话只接收结构化结论。
- **按需加载与精简英文内核**：入口文件 [SKILL.md](SKILL.md) 仅约 **70–80 行**，且内部指令与 `references/` 剧本采用精简英文内核进一步压缩输入 Token；面向使用者的沟通、审查意见与验收回执仍**一律跟随你的提问语言（中文提问即全程中文回复）**。
- **零强依赖，支持可选联动**：不依赖额外插件即可在裸环境中直接运行；若本地已安装 `caveman-explore`、`caveman-review`、`caveman-commit` 或仓库已建立 `.codegraph/` 索引，将自动优先联动以进一步节省 Token。
- **动态模型路由**：默认 `auto` 模式动态适配当前环境可用的异构或轻量模型；也支持在配置或对话中显式指定（Pinned），不可用时如实提示而不静默替换。
- **跨客户端通用**：针对 T3 Code 提供 `orchestrator_capabilities` / `delegate_task` / `device_*` / `preview_*` 精细编排规范，在 Claude Code、Codex、Cursor 等客户端中自动映射到对应的原生子 Agent、设备与浏览器工具。
- **分级控制与熔断机制**：按改动规模分为 S / M / L 三级，避免小改动过度消耗；自动修复与复验闭环最多执行 **2 轮**，超出后停止并交由人工决策。

---

## 支持的工作场景（7 份按需剧本）

| 适用场景 | 按需剧本 | 节省成本方式 |
| :--- | :--- | :--- |
| 纯逻辑、算法或可单元测试复现的 Bug | [tdd-playbook.md](references/tdd-playbook.md) | 先编写 10–30 行最小失败单测，本地验证通过后再送审或端测 |
| ≥4 个相似文件改码、批量补单测、修 lint、多仓提交/PR | [worker-offload.md](references/worker-offload.md) | 主模型完成 1 份样板并输出蓝图，交由轻量 Worker 批量完成或分仓提交/起草 PR |
| 未知根因的偶现/跨层 Bug，或报错超 30 行 | [diagnose-first.md](references/diagnose-first.md) | 先通过只读定位与最小验证锁定根因再改码；长日志由轻量模型提炼摘要 |
| 跨多文件重构、拆分大文件、抽离公共模块 | [safe-refactor.md](references/safe-refactor.md) | 先锁定基线检查，再拆分为纯结构调整与纯逻辑变更两步执行 |
| npm 包、编译插件或基础库与业务项目联调 | [npm-package-probe.md](references/npm-package-probe.md) | 断链保护后先在 `node_modules` 快速试出预期产物，再反哺源码仓并 build/link 二次验证 |
| 多端同步适配、UI 视觉对拍、JSB/原生桥接排查 | [cross-platform-parity.md](references/cross-platform-parity.md) | 零编译检查跨端守卫与后缀文件、并行多端矩阵、基于截图一次性对齐样式、桥接问题先定性再改码 |
| 进入 Phase 2 交叉 Review 或端侧/回归验证 | [verify-carriers.md](references/verify-carriers.md) | 双视角盲审细则、7 种验证载体规范及派发/回传模板 |

**覆盖的 7 种验证载体**：iOS / Android 模拟器、物理真机（Android `adb -s` / iOS `devicectl`）、浏览器（H5 / Web）、纯库 / SDK 单测与 CLI 回归、React Native（Metro），以及中文跨端团队常用的**微信小程序**与**鸿蒙（HarmonyOS / `hdc`）**。

---

## 目录结构

本目录位于多 Skill 仓库的 `skills/budget-crew/` 下，自身保持 100% 独立自包含（支持通过 `--skill budget-crew` 单独安装）：

```text
budget-crew/
├── README.md                      # 英文说明文档（含中文跳转入口）
├── README.zh-CN.md                # 中文完整使用指南（你正在看的文件）
├── SKILL.md                       # Agent 主控入口（精简英文内核 + 中英双语触发描述）
└── references/                    # 按需加载的场景剧本（精简英文内核）
    ├── tdd-playbook.md            # 微 TDD 闭环
    ├── worker-offload.md          # 架构蓝图、Worker 批量执行与多仓提交/PR
    ├── diagnose-first.md          # 先取证再改码与长日志提炼
    ├── safe-refactor.md           # 基线锁定与两步重构
    ├── npm-package-probe.md       # npm 包热试探与 link 二次验证
    ├── cross-platform-parity.md   # 跨端一致、UI 对拍与桥接定性
    └── verify-carriers.md         # 交叉 Review 与 7 载体规范
```

---

## 安装与使用

### 1. 接入方式
- **单项目使用**：将 `skills/budget-crew/` 软链接或复制到项目的 `.agents/skills/budget-crew/` 下。
- **通过 Skills CLI 安装**：
  ```bash
  npx skills add sammyfeng0530/agent-skills --skill budget-crew
  # 可选：--list（查看全部 Skill）或 --all（一次全装）
  ```

### 2. 配置自动触发（推荐）
在项目根目录的 `AGENTS.md`（或 `CLAUDE.md`）中添加以下两条路由规则。日常纯问答几乎不增加上下文开销，仅在开发、修复或联调时自动启用 `budget-crew`：

```markdown
## 开发与验证默认流程
当任务涉及编写业务代码、修复 Bug、重构、npm 包编译联调或跨端验收时，必须先读取并遵循 `.agents/skills/budget-crew/SKILL.md`。纯技术咨询、只读调研或文档编辑跳过。
```

---

## 对话使用示例

### 一、一开始怎么开场（开局起手式）

如果未配置 `AGENTS.md` 自动触发，或者希望在当前会话里明确分工，可以在第一句直接定好基调：

- **全自动开场（不指定模型，交给系统自动路由）**：
  > 本次任务按 `budget-crew` 流程执行：主会话只负责定位与核心修改，交叉 Review、批改和端侧验证按本机可用模型自动分配并委派给子 Agent，主会话保持精简。先帮我排查 `apps/cart` 中【具体问题描述】。
- **开局统一指定模型（整场会话复用，无需每轮重复说明）**：
  > 本次会话全程遵循 `budget-crew`：主开发由当前模型负责；Reviewer-1 使用 `gemini-4-neon`，Reviewer-2 使用 `GPT-6.3 Astra`，Worker 和 Verifier 统一使用 `DeepSeek-V4.1-Flash-Local`（如本机不可用请先告诉我可用列表）。先帮我处理【具体任务】。

---

### 二、不同场景下怎么说

#### 1. 日常修 Bug + 真机 / 模拟器验证
> 按 `budget-crew` 排查并修复 `apps/cart` 结算页点击确认按钮无响应的问题。改完后走交叉 Review，并派 Verifier 在已连接的 Android 真机（`serial: <设备号>`）/ iOS 模拟器上编译验证，截图确认。

#### 2. 纯逻辑 / 可复现回归 Bug（触发微 TDD 闭环）
> 按 `budget-crew` 修复 `packages/utils/price.ts` 的优惠券分摊精度问题。这是一个纯计算逻辑 Bug，先走 TDD 剧本写最小失败单测确认复现，本地单测跑通后再进 Review。

#### 3. 批量改码 / 补单元测试 / 清理 Lint / 多仓提交（触发蓝图 + Worker 批改）
> 按 `budget-crew` 把 `src/components/` 下 12 个组件里的旧版埋点调用迁移为新 SDK。你先改好 1 个代表组件并输出蓝图，剩下 11 个交给 Worker 子 Agent 批量迁移并跑通类型检查，完成后再抽检送审。

#### 4. 原因不明 / 编译或 CI 报错很长（触发先取证 + 日志提炼）
> 按 `budget-crew` 排查当前构建报错（日志较长）。先不要直接改业务代码，先把报错交给轻量模型提炼根因与首个报错位置，再列出最可能的两个假设取证确认。

#### 5. 跨多文件重构（触发锁基线 + 两步重构）
> 按 `budget-crew` 拆分并重构 `src/store/order/` 模块。请严格分两步：先由子 Agent 锁定现有单测基线，第一步只做文件拆分和函数提取并复核基线无新增失败，第二步再改动业务逻辑送审。

#### 6. npm 包 / 编译插件联调（触发 `node_modules` 热试探 + Link 二次验证）
> 按 `budget-crew` 联调 `@scope/build-plugin` 在业务项目 `examples/demo` 下的产物异常：先核对版本并断开软/硬链接，直接在 `examples/demo/node_modules` 里试出预期编译产物；确认方案后改回源码仓并还原 `node_modules`，最后由 Verifier 走源码构建、link、清缓存并回传 `realpath` 与校验哈希完成二次验证。

#### 7. 多端同步适配 / UI 对拍 / 混合桥接（H5、微信小程序、鸿蒙、RN）
- **浏览器 H5 UI 对拍**：
  > 按 `budget-crew` 修复 H5 活动页吸顶错位问题，改完后派 Verifier 用共享浏览器打开目标页面截图对拍，一次列出全部视觉偏差并修齐。
- **微信小程序 + 鸿蒙多端回归**：
  > 按 `budget-crew` 同步修复该基础组件的兼容问题，需要同时验证微信小程序与鸿蒙端（HarmonyOS）；交叉 Review 重点检查未守卫的 Web API 与后缀文件同步，验证阶段并发跑两端的构建与冒烟并汇总结果矩阵。
- **JSB / 原生混合桥接异常**：
  > 按 `budget-crew` 排查混合容器下分享回调偶现失败的问题，先核对双端入参类型契约并抓最小桥接日志，先定性属于前端侧还是原生宿主侧再改码。

---

### 三、过程中如何临时调整（常用指令）

- **小改动降级，省去端测**：
  > 这个改动只涉及类型定义，按 S 级处理，主会话自检即可，不用派 Verifier。
- **核心改动升级，强制双审全验**：
  > 这块属于核心交易链路，按 L 级走，必须 R1 + R2 双模型盲审，并把受影响的 H5 和微信小程序端都验证完。
- **遇到个别环境缺失先出部分结果**：
  > 鸿蒙真机暂时没连上如果返回 `BLOCKED` 先记录原因即可，H5 和微信小程序两路继续跑完并输出 `PARTIAL` 结果。
- **临时切换或固定某一路模型**：
  > 这一轮复核把 Reviewer-2 换成 `DeepSeek-V4-Pro-Local`，Verifier 指定连 `adb -s <serial>` 这台设备。

---

## 模型配置说明

[SKILL.md](SKILL.md) 中定义了 4 个角色槽位：**主开发（Main）**、**交叉审查 A（Reviewer-1，需求与结构）**、**交叉审查 B（Reviewer-2，边界与漏洞）**、**批改与验证（Worker / Verifier）**。

- **`auto` 模式（默认）**：动态识别当前环境已登录且可用的模型进行分配；若仅单个 Provider 可用，将降级并明确标注为「同 Provider 双视角审查」，不会将同模型冒充为异构双审。
- **显式指定模式（Pinned）**：可在 `SKILL.md` 中将 `auto` 替换为指定模型，或在对话中直接指定；若目标模型在当前机器上不可用，Agent 会如实说明原因并列出本机可用模型供选择，禁止静默替换。

> 说明：[SKILL.md](SKILL.md) 与剧本括号中所列模型名称仅作格式示意，实际可用模型列表一律以当前环境可用能力返回为准。

---

## 协作与质量约定

- **写隔离保护**：同一代码工作区同一时刻仅允许一个写者；多端并发打包或 `npm link` 试错需通过 `worktree` 或独立副本隔离，否则串行执行。
- **状态口径严谨**：最终收口划分为 `PASS`、`PARTIAL`、`FAIL`、`BLOCKED` 四种状态——存在非核心单端阻塞记为 `PARTIAL` 而非 `PASS`；视觉验收必须提供截图证据，禁止以运行日志替代；`npm link` 二次验证必须回传实际生效路径（`realpath`）与校验哈希。
- **保持工作区整洁**：验证截图与临时日志统一存放在 `/tmp/` 或会话 scratch 目录，不写入 Git 仓库目录。
