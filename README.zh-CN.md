**简体中文 | [English](README.md)**

# Agent Skills

由 **Sammy Feng** 维护的模块化 AI Agent 技能仓库，专注于高性价比、低 Token 消耗的工程实践，兼容 [skills.sh](https://skills.sh)（`npx skills add`）多 Skill 分发规范与本地软链接跨项目复用。

---

## Skills 总表

| Skill | 定位与简介 | 文档入口 | 安装参数 |
| :--- | :--- | :--- | :--- |
| [budget-crew](skills/budget-crew/SKILL.md) | 省 Token 多 Agent 协作工作流：主会话保持精简，按需调用微 TDD、蓝图外包批改/多仓提交、日志提炼、原子重构、npm 包热试探、跨端对拍，以及双模型盲审与 7 载体端侧/回归验证。 | [中文说明](skills/budget-crew/README.zh-CN.md) · [English](skills/budget-crew/README.md) | `--skill budget-crew` |

---

## 安装与复用

### 1. 通过 Skills CLI 安装
```bash
# 查看仓库内全部可用 Skill
npx skills add sammyfeng0530/agent-skills --list

# 安装单个 Skill
npx skills add sammyfeng0530/agent-skills --skill budget-crew

# 一次性安装全部 Skill
npx skills add sammyfeng0530/agent-skills --all
```

### 2. 本地软链接复用（推荐跨项目开发者使用）
将本仓库独立存放在本地固定目录，在需要使用的业务项目中软链接单个 Skill，修改一次即所有项目同步生效：
```bash
ln -s /path/to/agent-skills/skills/budget-crew /path/to/your-project/.agents/skills/budget-crew
```

---

## 仓库结构与新增规范

```text
agent-skills/
├── .gitignore
├── LICENSE                            # MIT 开源协议 — Sammy Feng
├── README.md                          # 英文总目录（海外门面）
├── README.zh-CN.md                    # 中文总目录
├── scripts/
│   └── validate-skills.sh             # 一键校验脚本（frontmatter、自包含链接、脱敏检查）
└── skills/
    └── budget-crew/
        ├── README.md                  # Skill 英文详细文档
        ├── README.zh-CN.md            # Skill 中文详细指南（含开场与 7 场景示例）
        ├── SKILL.md                   # 必需入口（frontmatter + 精简内核）
        └── references/                # 可选按需加载剧本
```

### 新增 Skill 约定
1. **统一收口在 `skills/`**：每个新 Skill 放在 `skills/<skill-name>/` 下，必须包含 `SKILL.md`。
2. **目录名与 `name` 严格一致**：`SKILL.md` 的 YAML frontmatter 中 `name` 必须等于所在目录名，且 `description` 明确写入触发/跳过边界。
3. **单 Skill 100% 自包含**：用户单独执行 `--skill <name>` 时 CLI 只会拷贝该子目录，因此 `SKILL.md` 与 `references/` 内严禁出现 `../` 跨出本 Skill 目录的引用。
4. **提交前跑校验**：
   ```bash
   ./scripts/validate-skills.sh
   ```

---

## 开源协议

[MIT](LICENSE) © 2026 Sammy Feng
