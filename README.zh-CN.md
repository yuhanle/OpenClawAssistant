# 呱呱AI 🐸

一个用于管理你的 OpenClaw 服务和AI助手「呱呱AI」的 Mac 应用程序。

![](./dashboard.png)

## ✅ 构建状态

**当前状态：构建成功！** 

应用已编译完成，位于：`~/Projects/WenxiManager/build/Debug/呱呱AI.app`

## 🚀 快速启动

### 方法一：直接运行（推荐）

```bash
open ~/Projects/WenxiManager/build/Debug/呱呱AI.app
```

### 方法二：复制到应用程序文件夹

```bash
cp -R ~/Projects/WenxiManager/build/Debug/呱呱AI.app /Applications/
# 然后从启动台打开「呱呱AI」
```

### 方法三：使用 Xcode 开发

```bash
cd ~/Projects/WenxiManager
open WenxiManager.xcodeproj
```

## ✨ 功能特性

### 📊 仪表盘
- 实时查看 OpenClaw 系统状态
- 显示当前模型、版本、会话 ID
- 网关状态监控（启动/停止/重启）

### 📝 记忆管理
- 浏览和编辑 MEMORY.md、SOUL.md、USER.md 等核心文件
- 查看每日记忆文件 (memory/YYYY-MM-DD.md)
- 内置 Markdown 编辑器

### 💬 快速对话
- 直接发送消息给 OpenClaw 服务
- 支持多频道（飞书、Telegram、Discord）
- 聊天记录本地保存

### 📜 会话历史
- 查看所有会话列表
- 显示会话类型、状态、最后活动时间

### 🛠️ 技能管理
- 查看已安装的技能列表
- 阅读 SKILL.md 文件
- 快速打开技能目录

### ⚙️ 配置设置
- 编辑 OpenClaw 配置文件
- 修改后提醒重启服务

### 💻 终端
- 内置命令行终端
- 快速执行 OpenClaw 命令
- 命令历史记录

## 📸 应用截图

应用界面采用 macOS 原生风格设计：
- 🎨 精美的应用图标（🐸 青蛙主题）
- 🌙 支持深色模式
- 📐 现代化的 SwiftUI 界面
- ⌨️ 完整的键盘快捷键支持

## ⌨️ 快捷键

| 快捷键 | 功能 |
|--------|------|
| `Cmd + R` | 刷新状态 |
| `Cmd + N` | 发送新消息 |
| `Cmd + Return` | 发送消息/执行命令 |

## 📁 项目结构

```
WenxiManager/
├── WenxiManager/
│   ├── WenxiManagerApp.swift      # 应用入口
│   ├── ContentView.swift          # 主界面布局
│   ├── AppViewModel.swift         # 应用状态管理
│   ├── DashboardView.swift        # 仪表盘视图
│   ├── MemoryManagementView.swift # 记忆管理视图
│   ├── QuickChatView.swift        # 快速对话视图
│   ├── SessionsView.swift         # 会话历史视图
│   ├── ConfigView.swift           # 配置设置视图
│   ├── SkillsView.swift           # 技能管理视图
│   ├── TerminalView.swift         # 终端视图
│   ├── Assets.xcassets/           # 应用资源
│   └── WenxiManager.entitlements  # 沙盒权限配置
├── WenxiManager.xcodeproj/        # Xcode 项目
├── build/                         # 构建输出
│   └── Debug/
│       └── 呱呱AI.app             # 编译好的应用 ✅
├── build.sh                       # 构建脚本
├── generate_icons.sh              # 图标生成脚本
├── launch.sh                      # 启动脚本
└── README.zh-CN.md               # 本文件
```

## 🛠️ 开发者信息

### 重新构建

```bash
cd ~/Projects/WenxiManager
./build.sh
```

### 生成新图标

```bash
cd ~/Projects/WenxiManager
./generate_icons.sh
```

## ⚠️ 注意事项

- 应用需要访问 `~/.openclaw/` 目录来读取配置和记忆文件
- 某些功能（如发送消息）需要 OpenClaw 网关正在运行
- 首次使用可能需要在系统设置 > 隐私与安全性中允许应用运行

## 📝 更新日志

### v1.0.0
- ✅ 初始版本发布
- ✅ 完整的仪表盘功能
- ✅ 记忆文件管理
- ✅ 快速对话功能
- ✅ 会话历史查看
- ✅ 技能管理
- ✅ 内置终端
- ✅ 精美青蛙主题图标

## 🐸 关于呱呱AI

这个应用帮助你管理 OpenClaw 服务，包括配置、记忆文件以及与AI助手「呱呱AI」的对话。

---

Made with ❤️

---

## 🌍 其他语言

- [English](./README.md)
- [日本語 (日文)](./README.ja-JP.md)
- [한국어 (韩文)](./README.ko-KR.md)