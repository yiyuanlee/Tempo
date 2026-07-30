import AppIntents
import Foundation

struct StartTodoIntent: AppIntent {
    static var title: LocalizedStringResource = "开始或继续待办"
    static var description = IntentDescription("开始或继续一条待办的预估耗时计时。")
    static var openAppWhenRun = false

    @Parameter(title: "待办")
    var todo: TodoEntity

    static var parameterSummary: some ParameterSummary {
        Summary("开始 \(\.$todo)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let item = try TodoRepository.sharedStore().start(id: todo.id)
        let phrase = item.accumulatedDuration > 0 ? "已继续" : "已开始"
        return .result(dialog: IntentDialog("\(phrase)「\(item.title)」"))
    }
}
