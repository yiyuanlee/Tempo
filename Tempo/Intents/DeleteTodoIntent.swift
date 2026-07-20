import AppIntents
import Foundation

struct DeleteTodoIntent: AppIntent {
    static var title: LocalizedStringResource = "Delete Todo"
    static var description = IntentDescription("删除一条 Tempo 待办。")
    static var openAppWhenRun = false

    @Parameter(title: "待办")
    var todo: TodoEntity

    static var parameterSummary: some ParameterSummary {
        Summary("删除 \(\.$todo)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let title = try TodoRepository.sharedStore().delete(id: todo.id)
        return .result(dialog: IntentDialog("已删除「\(title)」"))
    }
}
