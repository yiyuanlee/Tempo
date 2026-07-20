# Tempo

**中文 | [English](#english)**

以时间进度条呈现待办剩余时间的 iOS 应用。界面采用低对比度暖灰绿调，简约现代；可通过系统快捷指令（App Intents）操控。

---

## 简介

Tempo 帮助你直观看到每件事还剩多少时间：

- **截止日期倒计时**：从创建到截止，进度随时间推进；逾期以柔和赭石色提示
- **预估耗时计时**：设置时长后「开始」，进度按耗时消耗
- **快捷指令**：添加、列出、开始、完成、删除待办，无需打开 App 也能管理

## 功能

| 功能 | 说明 |
|------|------|
| 待办列表 | 品牌标题 Tempo + 细进度条列表 |
| 时间维度 | 同一事项可同时设置截止日期与预估耗时 |
| 进度优先级 | 已开始且有耗时 → 显示耗时进度；否则显示截止进度 |
| 交互 | 点按编辑、左滑完成/开始、右滑删除、长按菜单 |
| App Intents | Shortcuts / Siri 可调用的五个动作 |

## 技术栈

- SwiftUI + SwiftData（iOS 17+）
- App Intents / App Shortcuts
- Xcode 15+

## 快速开始

1. 用 Xcode 打开 `Tempo.xcodeproj`
2. 选择 Development Team 并签名
3. 运行到模拟器或真机（iOS 17+）
4. 在「快捷指令」App 中搜索 **Tempo**，使用添加 / 列出 / 开始 / 完成 / 删除

## 快捷指令

| 动作 | 作用 |
|------|------|
| Add Todo | 添加待办（可选截止日期、预估分钟） |
| List Open Todos | 列出未完成待办 |
| Start Todo | 开始预估耗时计时 |
| Complete Todo | 标记完成 |
| Delete Todo | 删除待办 |

## 项目结构

```
Tempo/
├── TempoApp.swift
├── Models/TodoItem.swift
├── Services/ProgressCalculator.swift
├── Services/SharedModelContainer.swift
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
    ├── CompleteTodoIntent.swift
    ├── DeleteTodoIntent.swift
    └── …
```

写操作统一经 `Services/TodoRepository.swift`（UI 用同一 `modelContext`，Shortcuts 用 `TodoRepository.sharedStore()`）。

## 许可证

私人项目，未声明开源许可证前请勿擅自再分发。

---

<a id="english"></a>

# Tempo

**[中文](#tempo) | English**

An iOS to-do app that shows remaining time as slim progress bars. Low-contrast warm grey-green UI, minimal and modern — controllable via Shortcuts (App Intents).

## Overview

Tempo makes time left on each task visible at a glance:

- **Deadline countdown**: Progress from creation to due date; overdue uses a soft ochre accent
- **Estimated duration**: Set a duration, tap Start, and watch the bar consume time
- **Shortcuts**: Add, list, start, complete, and delete todos without opening the app

## Features

| Feature | Description |
|---------|-------------|
| Todo list | Brand title Tempo + thin progress-bar rows |
| Time dimensions | A task can have both a deadline and an estimated duration |
| Progress priority | Started + duration → duration bar; otherwise deadline bar |
| Gestures | Tap to edit, swipe to complete/start/delete, long-press menu |
| App Intents | Five actions for Shortcuts / Siri |

## Stack

- SwiftUI + SwiftData (iOS 17+)
- App Intents / App Shortcuts
- Xcode 15+

## Getting started

1. Open `Tempo.xcodeproj` in Xcode
2. Select your Development Team and signing
3. Run on a simulator or device (iOS 17+)
4. In the **Shortcuts** app, search for **Tempo** to add / list / start / complete / delete

## Shortcuts

| Action | Purpose |
|--------|---------|
| Add Todo | Create a todo (optional deadline & duration in minutes) |
| List Open Todos | List incomplete todos |
| Start Todo | Start the estimated-duration timer |
| Complete Todo | Mark as done |
| Delete Todo | Remove a todo |

All writes go through `Services/TodoRepository.swift` (UI shares the SwiftUI `modelContext`; Shortcuts use `TodoRepository.sharedStore()`).

## License

Private project — do not redistribute until a license is declared.
