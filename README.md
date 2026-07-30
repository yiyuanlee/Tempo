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
    ├── CompleteTodoIntent.swift
    ├── DeleteTodoIntent.swift
    └── …
```

写操作统一经 `Services/TodoRepository.swift`（UI 用同一 `modelContext`，Shortcuts 用 `TodoRepository.sharedStore()`）。
进度计算经纯数据 `ProgressInput`，展示色由 `TempoTheme` 映射。

## 改进建议

按优先级排列，便于后续迭代：

### 正确性与结构

- **保存失败可见**：列表与编辑页仍有 `try?` / 空 `catch`，失败时应弹出提示而非静默忽略
- **`id` 唯一约束**：为 `TodoItem.id` 添加 `@Attribute(.unique)`，避免 Shortcuts 按 UUID 查找歧义
- **按 id 查询**：`TodoRepository.items(ids:)` 改为 `#Predicate`，避免全表扫描

### 体验

- **计时暂停 / 继续**：补充累计已用时字段与列表操作，避免只能进编辑页清空 `startedAt`
- **备注与排序**：列表展示 `notes`；支持拖拽调整 `sortOrder`
- **双时间维度**：同时有截止与已开始耗时时，增加次要文案或详情双进度条
- **逾期编辑**：编辑页 `DatePicker` 放宽下限，便于修正已逾期事项

### 质量与扩展

- **单元测试**：为 `ProgressCalculator`（`ProgressInput`）与内存库下的 `TodoRepository` 增加测试 target
- **App Group → Widget / 通知**：共享 store 后做桌面小组件与截止提醒
- **Intent 文案统一**：Shortcuts 动作标题与描述统一中/英，或抽本地化表
- **无障碍**：Dynamic Type、VoiceOver 标签，固定字号可逐步放开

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
Progress uses pure `ProgressInput`; colors are mapped in `TempoTheme`.

## Improvement ideas

Prioritized for future iteration:

### Correctness & structure

- **Surface save failures**: Replace silent `try?` / empty `catch` in list and edit flows with user-visible alerts
- **Unique `id`**: Mark `TodoItem.id` with `@Attribute(.unique)` to avoid Shortcuts lookup ambiguity
- **Predicate by id**: Change `TodoRepository.items(ids:)` to `#Predicate` instead of full-table scan

### Experience

- **Pause / resume timer**: Persist accumulated elapsed time; expose pause from the list (not only by clearing `startedAt` in edit)
- **Notes & sorting**: Show `notes` in the list; allow drag-reorder via `sortOrder`
- **Dual time dimensions**: When both deadline and an active duration exist, show secondary copy or dual bars in detail
- **Overdue editing**: Relax the edit `DatePicker` lower bound so overdue deadlines can be corrected

### Quality & platform

- **Unit tests**: Cover `ProgressCalculator` (`ProgressInput`) and `TodoRepository` with an in-memory container
- **App Group → Widget / notifications**: Share the store, then add home-screen widgets and deadline reminders
- **Intent copy consistency**: Unify Shortcut titles/descriptions (or extract localization)
- **Accessibility**: Dynamic Type and VoiceOver labels; ease fixed font sizes over time

## License

Private project — do not redistribute until a license is declared.
