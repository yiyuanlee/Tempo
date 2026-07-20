import AppIntents
import Foundation

struct CompleteTodoIntent: AppIntent {
    static var title: LocalizedStringResource = "Complete Todo"
    static var description = IntentDescription("将 Tempo 待办标记为完成。")
    static var openAppWhenRun = false

    @Parameter(title: "待办")
    var todo: TodoEntity

    static var parameterSummary: some ParameterSummary {
        Summary("完成 \(\.$todo)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let item = try TodoRepository.sharedStore().complete(id: todo.id)
        return .result(dialog: IntentDialog("已完成「\(item.title)」"))
    }
}
