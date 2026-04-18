---
name: cc-done-notifier
description: >-
  Use when the user wants to set up macOS notifications for Claude Code or
  OpenAI Codex task completion - installs notification hook with multi-editor
  support so a system banner fires every time Claude or Codex finishes a task
metadata:
  author: elexingyu
  version: 1.1.0
  title: Claude Code / Codex 任务完成通知
  description_zh: >-
    安装并配置任务完成通知，支持 Claude Code 和 OpenAI Codex，当任务完成时发送 macOS 系统通知，
    自动检测 Zed、Cursor、VS Code、iTerm2、Warp 等编辑器并点击跳转
  license: MIT
---

# cc-done-notifier

## Overview

配置 Claude Code 和/或 OpenAI Codex 在每次完成任务时弹出 macOS 系统通知，点击通知自动跳回当前运行的编辑器。

**支持的工具：**
- **Claude Code** — 通过 `settings.json` 的 `hooks.Stop` 事件触发
- **OpenAI Codex** — 通过 `config.toml` 的 `notify` 字段触发

**通知策略：** 使用 `osascript`（系统原生，无需额外权限）发送通知，不依赖 `terminal-notifier` 的授权状态。

**关键限制：** 仅支持 macOS。

**完成标准：** 安装完成后必须确认用户实际收到通知弹窗，才算安装成功。

## When to Use

- 用户希望 Claude Code 或 Codex 完成任务后收到系统通知
- 用户提到"任务完成通知"、"cc-done-notifier"、"Stop hook 通知"、"Codex 通知"

**不适用：**
- Linux / Windows 环境
- 用户只想了解 hook 机制（无需安装）

## Quick Reference

### Claude Code

| 步骤 | 命令 |
|------|------|
| 检查用户名 | `whoami` |
| 部署脚本 | `cp <skill_dir>/scripts/notify.sh ~/.claude/hooks/notify.sh && chmod +x ~/.claude/hooks/notify.sh` |
| 测试通知 | `bash ~/.claude/hooks/notify.sh` |
| 配置 settings.json | 在 `hooks.Stop` 中追加命令 |

### OpenAI Codex

| 步骤 | 命令 |
|------|------|
| 检查用户名 | `whoami` |
| 部署脚本 | `cp <skill_dir>/scripts/notify.sh ~/.codex/hooks/notify.sh && chmod +x ~/.codex/hooks/notify.sh` |
| 测试通知 | `bash ~/.codex/hooks/notify.sh` |
| 配置 config.toml | 添加 `notify` 字段 |

## Installation Workflow

### Step 1: 环境检测

```bash
whoami
```

同时检测用户安装了哪些工具：

```bash
# 检测 Claude Code
[ -d ~/.claude ] && echo "CLAUDE_CODE=yes" || echo "CLAUDE_CODE=no"
# 检测 Codex
[ -f ~/.codex/config.toml ] && echo "CODEX=yes" || echo "CODEX=no"
```

根据检测结果：
- **两者都有** → 询问用户要配置哪个（可以都配置）
- **只有 Claude Code** → 直接走 Claude Code 流程
- **只有 Codex** → 直接走 Codex 流程
- **都没有** → 告知用户需要先安装至少一个工具

### Step 2: 部署 notify.sh 脚本

根据 Step 1 确定的目标工具，部署到对应目录：

**Claude Code：**
```bash
mkdir -p ~/.claude/hooks
cp <skill_dir>/scripts/notify.sh ~/.claude/hooks/notify.sh
chmod +x ~/.claude/hooks/notify.sh
```

**Codex：**
```bash
mkdir -p ~/.codex/hooks
cp <skill_dir>/scripts/notify.sh ~/.codex/hooks/notify.sh
chmod +x ~/.codex/hooks/notify.sh
```

如果两者都要配置，两个目录都部署。

脚本逻辑：用 `osascript` 发送通知（无需额外授权），按优先级检测运行中的编辑器（Zed → Cursor → VS Code → iTerm2 → Warp → Ghostty → Terminal）并激活对应应用。脚本会根据自身所在路径自动显示 "Claude Code" 或 "Codex" 标题。

### Step 3: 配置

#### Step 3a: 配置 Claude Code（settings.json）

读取 `~/.claude/settings.json`，在 `hooks.Stop` 数组中追加一条记录：

```json
{
  "matcher": "",
  "hooks": [
    {
      "type": "command",
      "command": "bash /Users/<username>/.claude/hooks/notify.sh"
    }
  ]
}
```

**注意：**
- 路径使用绝对路径，替换 `<username>` 为实际用户名
- 如果 `hooks.Stop` 不存在，创建完整结构；如果已存在，**追加**而非替换
- 读取文件 → 修改 → 告知用户变更内容 → 确认后写入

#### Step 3b: 配置 OpenAI Codex（config.toml）

读取 `~/.codex/config.toml`，添加或更新 `notify` 字段：

```toml
notify = [ "/bin/sh", "/Users/<username>/.codex/hooks/notify.sh" ]
```

**注意：**
- 如果已有 `notify` 行，替换为新路径；如无，在文件顶部配置区域添加
- 路径使用绝对路径，替换 `<username>` 为实际用户名
- 读取文件 → 修改 → 告知用户变更内容 → 确认后写入

### Step 4: 验证（必须完成，不可跳过）

对每个已配置的工具分别运行测试：

**Claude Code：**
```bash
bash ~/.claude/hooks/notify.sh
```

**Codex：**
```bash
bash ~/.codex/hooks/notify.sh
```

**立即询问用户：** "你看到通知弹出了吗？"

根据回答进入对应分支：

- **弹出了** → 安装完成 ✅，提示用户注意通知样式设置（见下方 Tips）
- **没有弹出** → 进入 Troubleshooting 流程，直到解决

## Troubleshooting（验证失败时逐步执行）

> **原则：逐步排查，每步都要再次运行测试命令确认是否解决，不要一次性给出所有方案。**
> 以下路径以 Claude Code 为例（`~/.claude/hooks/notify.sh`），Codex 用户替换为 `~/.codex/hooks/notify.sh`。

### T1: 检查脚本权限和内容

```bash
# Claude Code
ls -la ~/.claude/hooks/notify.sh
# Codex
ls -la ~/.codex/hooks/notify.sh
```

确认文件存在、有执行权限、第一行是 `#!/bin/bash`。

### T2: 直接运行 osascript 测试

```bash
osascript -e 'display notification "测试" with title "Claude Code"'
```

- **弹出** → 脚本本身有问题，检查 notify.sh 内容是否正确部署
- **没弹出** → 说明运行 Claude Code 的终端没有"自动化"权限，进入 T3

### T3: 授予终端自动化权限

**系统设置 → 隐私与安全 → 自动化 → 找到你的终端应用（Ghostty / Warp / iTerm2 / Terminal）→ 确认已开启**

授权后再次运行：
```bash
bash ~/.claude/hooks/notify.sh
```

- **弹出** → 安装完成 ✅
- **没弹出** → 进入 T4

### T4: 检查通知权限

**系统设置 → 通知 → 向下滚动找 Script Editor 或终端应用 → 确认"允许通知"已开启**

授权后再次运行测试命令。

### T5: 检查勿扰模式

确认系统右上角没有开启"专注模式"或"勿扰"。关闭后再次测试。

---

**若以上步骤均完成但仍无通知，告知用户并记录问题，不要强行声称安装成功。**

## Tips

- **通知样式建议改为"提醒"**：系统设置 → 通知 → Script Editor（或对应应用）→ 样式改为"提醒"，避免通知自动消失
- **点击通知跳转编辑器**：脚本会自动检测运行中的编辑器并激活，无需额外配置

## Known Issues

| 问题 | 原因 | 解决 |
|------|------|------|
| `terminal-notifier` 无反应 | 通知权限从未授予，后台调用无法触发授权弹窗 | 改用 osascript（本 skill v1.1 已默认切换） |
| `42plugin __hook` 未触发 | 已知问题，Stop 事件分发不工作 | 直接在 settings.json 配置命令（本 skill 已处理） |
| 通知一闪而过 | 通知样式为"横幅" | 系统设置 → 通知 → 样式改为"提醒" |
| osascript 也无反应 | 终端缺少"自动化"权限 | 系统设置 → 隐私与安全 → 自动化 → 开启 |
| Codex 通知不触发 | `config.toml` 中 `notify` 路径错误或脚本无执行权限 | 检查路径和 `chmod +x` |

## Supported Editors

| 编辑器 | 检测名称 |
|--------|---------|
| Zed | `Zed` |
| Cursor | `Cursor` |
| VS Code | `Code` |
| iTerm2 | `iTerm2` |
| Warp | `Warp` |
| Ghostty | `Ghostty` |
| Terminal.app | `Terminal` |

查询其他应用 Bundle ID：`osascript -e 'id of app "AppName"'`

## Resources

- `scripts/notify.sh` — 多编辑器检测通知脚本（osascript 优先，自动识别 Claude Code / Codex 调用来源）
