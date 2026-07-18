import Foundation
import SwiftData

@Model
final class TodoItem {
    var id: UUID
    var title: String
    var notes: String?
    var createdAt: Date
    var deadline: Date?
    var estimatedDuration: TimeInterval?
    var startedAt: Date?
    var isCompleted: Bool
    var completedAt: Date?
    var sortOrder: Int

    init(
        id: UUID = UUID(),
        title: String,
        notes: String? = nil,
        createdAt: Date = .now,
        deadline: Date? = nil,
        estimatedDuration: TimeInterval? = nil,
        startedAt: Date? = nil,
        isCompleted: Bool = false,
        completedAt: Date? = nil,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.createdAt = createdAt
        self.deadline = deadline
        self.estimatedDuration = estimatedDuration
        self.startedAt = startedAt
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.sortOrder = sortOrder
    }

    func markCompleted() {
        isCompleted = true
        completedAt = .now
    }

    func markIncomplete() {
        isCompleted = false
        completedAt = nil
    }

    func start() {
        guard startedAt == nil else { return }
        startedAt = .now
    }
}
