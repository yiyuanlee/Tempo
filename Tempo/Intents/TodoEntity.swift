import AppIntents
import Foundation
import SwiftData

struct TodoEntity: AppEntity {
    static var typeDisplayRepresentation = TypeDisplayRepresentation(name: "待办")
    static var defaultQuery = TodoEntityQuery()

    var id: UUID
    var title: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(title)")
    }

    init(id: UUID, title: String) {
        self.id = id
        self.title = title
    }

    init(item: TodoItem) {
        self.id = item.id
        self.title = item.title
    }
}

struct TodoEntityQuery: EntityQuery {
    func entities(for identifiers: [UUID]) async throws -> [TodoEntity] {
        let context = ModelContext(SharedModelContainer.shared)
        let idSet = Set(identifiers)
        let items = try context.fetch(FetchDescriptor<TodoItem>())
        return items
            .filter { idSet.contains($0.id) }
            .map(TodoEntity.init)
    }

    func suggestedEntities() async throws -> [TodoEntity] {
        let context = ModelContext(SharedModelContainer.shared)
        var descriptor = FetchDescriptor<TodoItem>(
            predicate: #Predicate { !$0.isCompleted },
            sortBy: [SortDescriptor(\.sortOrder, order: .reverse)]
        )
        descriptor.fetchLimit = 20
        return try context.fetch(descriptor).map(TodoEntity.init)
    }
}

extension TodoEntityQuery: EntityStringQuery {
    func entities(matching string: String) async throws -> [TodoEntity] {
        let context = ModelContext(SharedModelContainer.shared)
        let needle = string.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let descriptor = FetchDescriptor<TodoItem>(
            predicate: #Predicate { !$0.isCompleted },
            sortBy: [SortDescriptor(\.sortOrder, order: .reverse)]
        )
        let items = try context.fetch(descriptor)
        guard !needle.isEmpty else {
            return items.map(TodoEntity.init)
        }
        return items
            .filter { $0.title.lowercased().contains(needle) }
            .map(TodoEntity.init)
    }
}
