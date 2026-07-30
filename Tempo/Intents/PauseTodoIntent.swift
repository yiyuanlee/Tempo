import AppIntents
import Foundation

struct PauseTodoIntent: AppIntent {
    static var title: LocalizedStringResource = "暂停待办"
    static var description = IntentDescription("暂停一条正在计时的 Tempo 待办。")
    static var openAppWhenRun = false

    @Parameter(title: "待办")
    var todo: TodoEntity

    static var parameterSummary: some ParameterSummary {
        Summary("暂停 \(\.$todo)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let item = try TodoRepository.sharedStore().pause(id: todo.id)
        return .result(dialog: IntentDialog("已暂停「\(item.title)」"))
    }
}
