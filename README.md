# Agent Workspace — 个人 AI 科研与办公舒适区

面向个人科研与工程开发的 AI Agent 规范、技能（Skills）、插件（Plugins）与通用提示词（Prompts）配置仓库。  
目标：**一次沉淀，跨项目、跨机器、跨工具（Antigravity / dsh / Codex / Claude 等）一键复原**。

## 目录结构

```text
agent-workspace/
├── README.md                                  # 使用说明
├── install.sh                                 # 一键安装 / 同步脚本
├── prompts/                                   # 跨工具通用 Prompt（给 dsh / Web LLM 等直接复制）
│   └── experiment-discipline.md               # 科研实验与工程执行铁律（含资源成本估算模板）
└── plugins/                                   # Antigravity 全局插件包（Rules + Skills）
    └── experiment-discipline/                 # 科研实验纪律：性能体检、成本估算、最小隔离排障、Gate 推进
        ├── plugin.json
        ├── rules/
        │   └── AGENTS.md                      # 常驻自动生效的 6 条硬性红线
        └── skills/
            └── experiment-discipline/
                └── SKILL.md                   # 详细执行 SOP、资源估算表模板与诊断清单
```

## 快速上手（新机器一键拉起）

```bash
git clone git@github.com:LRQ577/agent-workspace.git ~/agent-workspace
cd ~/agent-workspace
./install.sh
```

常用参数：

```bash
# 默认：软链接方式同步到 ~/.gemini/config/plugins/（git pull 即自动更新）
./install.sh

# 复制模式（不使用软链接）
./install.sh --copy

# 查看当前安装状态
./install.sh --status

# 导出精简版 AGENTS.md 到指定项目目录（供 dsh / Codex / Claude 等读取）
./install.sh --export-agents /path/to/your/project
```

## 内置能力一览

### 1. `experiment-discipline`（科研实验与工程执行纪律）
源于真实多卡机器人/VLA 实验复盘，避免算力浪费与无效返工：
- **跑前硬件与吞吐体检**：GPU 机器强制验证硬件渲染（`glx`/`egl`），严禁默认写死 `osmesa` 软渲染；禁止子进程循环重复冷加载大模型；先跑 1 个最小单元测速，异常慢立刻止损排查。
- **大成本任务前置估算门禁**：预计 >10 分钟、多 GPU、产生 API Token 费用、多 checkpoint 训练或 >5 GB 磁盘写入前，必须基于实测输出「时间 / GPU 显存 / Token 与费用 / 磁盘增量 / 止损阈值」估算表。
- **最小因果隔离排障**：训练/评测崩塌时禁止盲换数据/超参，先做张量 parity、0-step/1-step 等价性检查和独立目录 2×2 隔离。
- **Gate 驱动扩量**：严格 `Stage 0（冒烟+测速）→ Stage 1（小样本决策 Gate）→ Stage 2（锁定口径全量）`。
- **热路径极简与假设优先**：在线仿真/推理主循环零重型同步调用；先对齐可证伪假设与主表再写脚本。

> 给 `dsh` 或网页版模型使用时，直接复制 [prompts/experiment-discipline.md](prompts/experiment-discipline.md) 即可。

## 后续如何持续扩展你的舒适区

1. **新增插件**：在 `plugins/<new-plugin>/` 下新建 `plugin.json`、`rules/AGENTS.md` 和/或 `skills/<skill>/SKILL.md`，重新执行 `./install.sh` 即可全局生效。
2. **新增通用 Prompt**：把常用写作、审稿、代码审查提示词放到 `prompts/` 目录。
3. **跨机器同步**：

```bash
cd ~/agent-workspace
git add -A && git commit -m "feat: update skills/rules" && git push
```

> **安全提醒**：切勿将 `.credentials.yaml`、API Key、Token 或项目隐私数据提交到本仓库。
