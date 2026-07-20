import AppIntents
import Foundation

struct ListTodosIntent: AppIntent {
    static var title: LocalizedStringResource = "List Open Todos"
    static var description = IntentDescription("列出 Tempo 中未完成的待办。")
    static var openAppWhenRun = false

    static var parameterSummary: some ParameterSummary {
        Summary("列出未完成待办")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<[TodoEntity]> & ProvidesDialog {
        let items = try TodoRepository.sharedStore().openItems().map(TodoEntity.init)

        let dialog: IntentDialog
        if items.isEmpty {
            dialog = IntentDialog("没有未完成的待办")
        } else {
            dialog = IntentDialog("共 \(items.count) 条未完成待办")
        }

        return .result(value: items, dialog: dialog)
    }
}
