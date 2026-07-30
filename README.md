# Tempo

**中文 | [English](#english)**

以时间进度条呈现待办剩余时间的 iOS 应用。界面采用低对比度暖灰绿调，简约现代；可通过系统快捷指令（App Intents）操控。

---

## 简介

Tempo 帮助你直观看到每件事还剩多少时间：

- **截止日期倒计时**：从创建到截止，进度随时间推进；逾期以柔和赭石色提示
- **预估耗时计时**：设置时长后开始 / 暂停 / 继续，进度按累计耗时消耗
- **快捷指令**：添加、列出、开始、暂停、完成、删除待办

## 功能

| 功能 | 说明 |
|------|------|
| 待办列表 | 品牌标题 Tempo + 细进度条；展示备注 |
| 时间维度 | 可同时设置截止日期与预估耗时；主进度条旁显示次要截止文案 |
| 计时控制 | 开始 / 暂停 / 继续；左滑与长按菜单均可操作 |
| 排序 | 左上角「排序」拖拽调整进行中事项顺序 |
| 交互 | 点按编辑、滑动完成/删除、保存失败有提示 |
| App Intents | Shortcuts / Siri 可调用的六个动作 |

## 技术栈

- SwiftUI + SwiftData（iOS 17+）
- App Intents / App Shortcuts
- `TodoRepository` 统一写路径；`ProgressCalculator` + `ProgressInput` 纯数据进度计算
- Xcode 15+

## 快速开始

1. 用 Xcode 打开 `Tempo.xcodeproj`
2. 选择 Development Team 并签名
3. 运行到模拟器或真机（iOS 17+）
4. 在「快捷指令」中搜索 **Tempo**

## 快捷指令

| 动作 | 作用 |
|------|------|
| 添加待办 | 添加（可选截止日期、预估分钟） |
| 列出未完成待办 | 列出未完成项 |
| 开始或继续待办 | 开始 / 继续耗时计时 |
| 暂停待办 | 暂停当前计时 |
| 完成待办 | 标记完成 |
| 删除待办 | 删除 |

## 项目结构

```
Tempo/
├── TempoApp.swift
├── Models/TodoItem.swift
├── Services/ProgressCalculator.swift
├── Services/SharedModelContainer.swift
├── Services/TodoRepository.swift
├── Theme/TempoTheme.swift
├── Views/
│   ├── ContentView.swift
│   ├── TodoRowView.swift
│   ├── AddEditTodoView.swift
│   └── EmptyStateView.swift
└── Intents/
    ├── AddTodoIntent.swift
    ├── ListTodosIntent.swift
    ├── StartTodoIntent.swift
    ├── PauseTodoIntent.swift
    ├── CompleteTodoIntent.swift
    ├── DeleteTodoIntent.swift
    └── …
```

## 近期改进

- 暂停 / 继续计时（`accumulatedDuration`）
- 列表备注、双时间维度次要文案、拖拽排序
- 保存失败 Alert；逾期事项可编辑截止日期
- `id` 唯一约束；按 id 查询；Intent 标题中文化
- Repository 统一写入；Calculator 与主题解耦

## 许可证

私人项目，未声明开源许可证前请勿擅自再分发。

---

<a id="english"></a>

# Tempo

**[中文](#tempo) | English**

An iOS to-do app that shows remaining time as slim progress bars. Low-contrast warm grey-green UI — controllable via Shortcuts (App Intents).

## Overview

- **Deadline countdown** with soft overdue styling
- **Estimated duration** with start / pause / resume and accumulated elapsed time
- **Shortcuts** for add, list, start, pause, complete, delete

## Features

| Feature | Description |
|---------|-------------|
| Todo list | Brand title + progress bars; notes visible on rows |
| Dual time | Deadline + duration; secondary copy when duration drives the bar |
| Timer | Start / pause / resume via swipe or context menu |
| Reorder | Toolbar “排序” enables drag-reorder for open items |
| Errors | Save/action failures surface as alerts |
| App Intents | Six Shortcut / Siri actions |

## Stack

- SwiftUI + SwiftData (iOS 17+)
- App Intents / App Shortcuts
- `TodoRepository` for writes; `ProgressCalculator` + `ProgressInput` for pure progress math
- Xcode 15+

## Getting started

1. Open `Tempo.xcodeproj` in Xcode
2. Select your Development Team and signing
3. Run on a simulator or device (iOS 17+)
4. Search for **Tempo** in the Shortcuts app

## Shortcuts

| Action | Purpose |
|--------|---------|
| 添加待办 | Create a todo |
| 列出未完成待办 | List incomplete todos |
| 开始或继续待办 | Start or resume duration timer |
| 暂停待办 | Pause the timer |
| 完成待办 | Mark done |
| 删除待办 | Delete |

## Recent improvements

- Pause / resume with `accumulatedDuration`
- Notes on rows, dual-time secondary copy, drag reorder
- Alert on failures; overdue deadlines editable
- Unique `id`, id-based lookup, Chinese Intent titles
- Shared `TodoRepository`; theme-decoupled calculator

## License

Private project — do not redistribute until a license is declared.
