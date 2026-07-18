import AppIntents
import Foundation
import SwiftData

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
        let context = ModelContext(SharedModelContainer.shared)
        let targetID = todo.id
        let descriptor = FetchDescriptor<TodoItem>(
            predicate: #Predicate { $0.id == targetID }
        )
        guard let item = try context.fetch(descriptor).first else {
            throw TempoIntentError.notFound
        }

        let title = item.title
        context.delete(item)
        try context.save()

        return .result(dialog: IntentDialog("已删除「\(title)」"))
    }
}
