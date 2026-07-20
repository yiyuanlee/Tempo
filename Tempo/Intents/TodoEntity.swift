import AppIntents
import Foundation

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
        try await MainActor.run {
            try TodoRepository.sharedStore().items(ids: identifiers).map(TodoEntity.init)
        }
    }

    func suggestedEntities() async throws -> [TodoEntity] {
        try await MainActor.run {
            try TodoRepository.sharedStore().openItems(limit: 20).map(TodoEntity.init)
        }
    }
}

extension TodoEntityQuery: EntityStringQuery {
    func entities(matching string: String) async throws -> [TodoEntity] {
        try await MainActor.run {
            try TodoRepository.sharedStore().searchOpen(matching: string).map(TodoEntity.init)
        }
    }
}
