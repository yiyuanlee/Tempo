import Foundation
import SwiftData

enum TodoRepositoryError: Error, CustomLocalizedStringResourceConvertible {
    case emptyTitle
    case notFound
    case noDuration

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .emptyTitle:
            return "标题不能为空"
        case .notFound:
            return "未找到该待办"
        case .noDuration:
            return "该待办没有预估耗时，无法开始计时"
        }
    }
}

struct TodoDraft {
    var title: String
    var notes: String? = nil
    var deadline: Date? = nil
    var estimatedDuration: TimeInterval? = nil
    /// When true and duration is set, ensure `startedAt` is populated.
    var isStarted: Bool = false
}

@MainActor
final class TodoRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    /// Fresh context on the shared store — for App Intents and background entry points.
    static func sharedStore() -> TodoRepository {
        TodoRepository(context: ModelContext(SharedModelContainer.shared))
    }

    // MARK: - Reads

    func item(id: UUID) throws -> TodoItem {
        let targetID = id
        let descriptor = FetchDescriptor<TodoItem>(
            predicate: #Predicate { $0.id == targetID }
        )
        guard let item = try context.fetch(descriptor).first else {
            throw TodoRepositoryError.notFound
        }
        return item
    }

    func items(ids: [UUID]) throws -> [TodoItem] {
        guard !ids.isEmpty else { return [] }
        let idSet = Set(ids)
        let items = try context.fetch(FetchDescriptor<TodoItem>())
        return items.filter { idSet.contains($0.id) }
    }

    func openItems(limit: Int? = nil) throws -> [TodoItem] {
        var descriptor = FetchDescriptor<TodoItem>(
            predicate: #Predicate { !$0.isCompleted },
            sortBy: [
                SortDescriptor(\.sortOrder, order: .reverse),
                SortDescriptor(\.createdAt, order: .reverse)
            ]
        )
        if let limit {
            descriptor.fetchLimit = limit
        }
        return try context.fetch(descriptor)
    }

    func searchOpen(matching string: String) throws -> [TodoItem] {
        let needle = string.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let items = try openItems()
        guard !needle.isEmpty else { return items }
        return items.filter { $0.title.lowercased().contains(needle) }
    }

    // MARK: - Writes

    @discardableResult
    func add(_ draft: TodoDraft) throws -> TodoItem {
        let trimmed = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw TodoRepositoryError.emptyTitle
        }

        let item = TodoItem(
            title: trimmed,
            notes: normalizedNotes(draft.notes),
            deadline: draft.deadline,
            estimatedDuration: draft.estimatedDuration,
            startedAt: startedAtValue(for: draft),
            sortOrder: try nextSortOrder()
        )
        context.insert(item)
        try save()
        return item
    }

    func update(_ item: TodoItem, with draft: TodoDraft) throws {
        let trimmed = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw TodoRepositoryError.emptyTitle
        }

        item.title = trimmed
        item.notes = normalizedNotes(draft.notes)
        item.deadline = draft.deadline
        item.estimatedDuration = draft.estimatedDuration
        applyStartedState(to: item, draft: draft)
        try save()
    }

    func toggleCompletion(_ item: TodoItem) throws {
        if item.isCompleted {
            item.markIncomplete()
        } else {
            item.markCompleted()
        }
        try save()
    }

    func complete(_ item: TodoItem) throws {
        item.markCompleted()
        try save()
    }

    @discardableResult
    func complete(id: UUID) throws -> TodoItem {
        let item = try item(id: id)
        try complete(item)
        return item
    }

    func markIncomplete(_ item: TodoItem) throws {
        item.markIncomplete()
        try save()
    }

    func start(_ item: TodoItem) throws {
        guard item.estimatedDuration != nil else {
            throw TodoRepositoryError.noDuration
        }
        item.start()
        try save()
    }

    @discardableResult
    func start(id: UUID) throws -> TodoItem {
        let item = try item(id: id)
        try start(item)
        return item
    }

    func delete(_ item: TodoItem) throws {
        context.delete(item)
        try save()
    }

    @discardableResult
    func delete(id: UUID) throws -> String {
        let item = try item(id: id)
        let title = item.title
        try delete(item)
        return title
    }

    // MARK: - Helpers

    func nextSortOrder() throws -> Int {
        let descriptor = FetchDescriptor<TodoItem>(
            sortBy: [SortDescriptor(\.sortOrder, order: .reverse)]
        )
        let maxOrder = try context.fetch(descriptor).first?.sortOrder ?? 0
        return maxOrder + 1
    }

    private func save() throws {
        try context.save()
    }

    private func normalizedNotes(_ notes: String?) -> String? {
        guard let notes else { return nil }
        let trimmed = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    private func startedAtValue(for draft: TodoDraft) -> Date? {
        guard draft.estimatedDuration != nil, draft.isStarted else { return nil }
        return .now
    }

    private func applyStartedState(to item: TodoItem, draft: TodoDraft) {
        guard draft.estimatedDuration != nil else {
            item.startedAt = nil
            return
        }
        if draft.isStarted {
            if item.startedAt == nil {
                item.startedAt = .now
            }
        } else {
            item.startedAt = nil
        }
    }
}
