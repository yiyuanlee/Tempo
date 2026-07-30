import Foundation
import SwiftData

@Model
final class TodoItem {
    @Attribute(.unique) var id: UUID
    var title: String
    var notes: String?
    var createdAt: Date
    var deadline: Date?
    var estimatedDuration: TimeInterval?
    /// Start of the current running segment; `nil` when idle or paused.
    var startedAt: Date?
    /// Elapsed time banked from previous running segments.
    var accumulatedDuration: TimeInterval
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
        accumulatedDuration: TimeInterval = 0,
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
        self.accumulatedDuration = accumulatedDuration
        self.isCompleted = isCompleted
        self.completedAt = completedAt
        self.sortOrder = sortOrder
    }

    var isTimerRunning: Bool {
        startedAt != nil
    }

    var hasTimerProgress: Bool {
        guard let estimatedDuration, estimatedDuration > 0 else { return false }
        return startedAt != nil || accumulatedDuration > 0
    }

    func markCompleted(at date: Date = .now) {
        if let startedAt {
            accumulatedDuration += date.timeIntervalSince(startedAt)
            self.startedAt = nil
        }
        isCompleted = true
        completedAt = date
    }

    func markIncomplete() {
        isCompleted = false
        completedAt = nil
    }

    func start(at date: Date = .now) {
        guard estimatedDuration != nil, startedAt == nil else { return }
        startedAt = date
    }

    func pause(at date: Date = .now) {
        guard let startedAt else { return }
        accumulatedDuration += date.timeIntervalSince(startedAt)
        self.startedAt = nil
    }

    func resetTimer() {
        startedAt = nil
        accumulatedDuration = 0
    }

    func elapsed(at date: Date = .now) -> TimeInterval {
        let segment = startedAt.map { date.timeIntervalSince($0) } ?? 0
        return max(accumulatedDuration + segment, 0)
    }
}
