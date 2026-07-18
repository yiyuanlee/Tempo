import AppIntents
import Foundation
import SwiftData

struct ListTodosIntent: AppIntent {
    static var title: LocalizedStringResource = "List Open Todos"
    static var description = IntentDescription("列出 Tempo 中未完成的待办。")
    static var openAppWhenRun = false

    static var parameterSummary: some ParameterSummary {
        Summary("列出未完成待办")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<[TodoEntity]> & ProvidesDialog {
        let context = ModelContext(SharedModelContainer.shared)
        let descriptor = FetchDescriptor<TodoItem>(
            predicate: #Predicate { !$0.isCompleted },
            sortBy: [
                SortDescriptor(\.sortOrder, order: .reverse),
                SortDescriptor(\.createdAt, order: .reverse)
            ]
        )
        let items = try context.fetch(descriptor).map(TodoEntity.init)

        let dialog: IntentDialog
        if items.isEmpty {
            dialog = IntentDialog("没有未完成的待办")
        } else {
            dialog = IntentDialog("共 \(items.count) 条未完成待办")
        }

        return .result(value: items, dialog: dialog)
    }
}
