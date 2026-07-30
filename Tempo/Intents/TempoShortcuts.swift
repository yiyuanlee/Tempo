import AppIntents

struct TempoShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        [
            AppShortcut(
                intent: AddTodoIntent(),
                phrases: [
                    "在\(.applicationName)添加待办",
                    "Add todo in \(.applicationName)"
                ],
                shortTitle: "添加待办",
                systemImageName: "plus.circle"
            ),
            AppShortcut(
                intent: ListTodosIntent(),
                phrases: [
                    "列出\(.applicationName)待办",
                    "List todos in \(.applicationName)"
                ],
                shortTitle: "列出待办",
                systemImageName: "list.bullet"
            ),
            AppShortcut(
                intent: StartTodoIntent(),
                phrases: [
                    "开始\(.applicationName)待办",
                    "Start todo in \(.applicationName)"
                ],
                shortTitle: "开始待办",
                systemImageName: "play.circle"
            ),
            AppShortcut(
                intent: PauseTodoIntent(),
                phrases: [
                    "暂停\(.applicationName)待办",
                    "Pause todo in \(.applicationName)"
                ],
                shortTitle: "暂停待办",
                systemImageName: "pause.circle"
            ),
            AppShortcut(
                intent: CompleteTodoIntent(),
                phrases: [
                    "完成\(.applicationName)待办",
                    "Complete todo in \(.applicationName)"
                ],
                shortTitle: "完成待办",
                systemImageName: "checkmark.circle"
            ),
            AppShortcut(
                intent: DeleteTodoIntent(),
                phrases: [
                    "删除\(.applicationName)待办",
                    "Delete todo in \(.applicationName)"
                ],
                shortTitle: "删除待办",
                systemImageName: "trash"
            )
        ]
    }
}
