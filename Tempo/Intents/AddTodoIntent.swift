import AppIntents
import Foundation
import SwiftData

struct AddTodoIntent: AppIntent {
    static var title: LocalizedStringResource = "Add Todo"
    static var description = IntentDescription("在 Tempo 中添加一条待办事项。")
    static var openAppWhenRun = false

    @Parameter(title: "标题")
    var title: String

    @Parameter(title: "截止日期", description: "可选")
    var deadline: Date?

    @Parameter(title: "预估分钟", description: "可选，预估耗时（分钟）")
    var durationMinutes: Int?

    static var parameterSummary: some ParameterSummary {
        Summary("添加待办 \(\.$title)") {
            \.$deadline
            \.$durationMinutes
        }
    }

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<String> & ProvidesDialog {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw TempoIntentError.emptyTitle
        }

        let context = ModelContext(SharedModelContainer.shared)
        let descriptor = FetchDescriptor<TodoItem>(
            sortBy: [SortDescriptor(\.sortOrder, order: .reverse)]
        )
        let nextOrder = ((try? context.fetch(descriptor).first?.sortOrder) ?? 0) + 1

        var duration: TimeInterval?
        if let minutes = durationMinutes, minutes > 0 {
            duration = TimeInterval(minutes * 60)
        }

        let item = TodoItem(
            title: trimmed,
            deadline: deadline,
            estimatedDuration: duration,
            sortOrder: nextOrder
        )
        context.insert(item)
        try context.save()

        return .result(
            value: item.id.uuidString,
            dialog: IntentDialog("已添加「\(trimmed)」")
        )
    }
}
