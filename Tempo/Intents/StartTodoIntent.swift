import AppIntents
import Foundation
import SwiftData

struct StartTodoIntent: AppIntent {
    static var title: LocalizedStringResource = "Start Todo"
    static var description = IntentDescription("开始一条待办的预估耗时计时。")
    static var openAppWhenRun = false

    @Parameter(title: "待办")
    var todo: TodoEntity

    static var parameterSummary: some ParameterSummary {
        Summary("开始 \(\.$todo)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let context = ModelContext(SharedModelContainer.shared)
        let targetID = todo.id
        let descriptor = FetchDescriptor<TodoItem>(
            predicate: #Predicate { $0.id == targetID }
        )
        guard let item = try context.fetch(descriptor).first else {
            throw TempoIntentError.notFound
        }

        guard item.estimatedDuration != nil else {
            throw TempoIntentError.noDuration
        }

        item.start()
        try context.save()

        return .result(dialog: IntentDialog("已开始「\(item.title)」"))
    }
}
