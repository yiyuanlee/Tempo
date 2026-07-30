import Foundation

enum ProgressKind: Equatable {
    case deadline
    case duration
    case none
}

enum ProgressAccent: Equatable {
    case accent
    case overdue
    case none
}

struct ProgressSnapshot: Equatable {
    var kind: ProgressKind
    var fraction: Double
    var remainingText: String
    /// Extra line when another time dimension is active but not driving the bar.
    var secondaryText: String?
    var isOverdue: Bool
    var accent: ProgressAccent
    var isPaused: Bool

    static let empty = ProgressSnapshot(
        kind: .none,
        fraction: 0,
        remainingText: "",
        secondaryText: nil,
        isOverdue: false,
        accent: .none,
        isPaused: false
    )
}

/// Pure time-progress input — free of SwiftUI and persistence types.
struct ProgressInput: Equatable {
    var isCompleted: Bool
    var createdAt: Date
    var deadline: Date?
    var estimatedDuration: TimeInterval?
    var startedAt: Date?
    var accumulatedDuration: TimeInterval

    init(
        isCompleted: Bool,
        createdAt: Date,
        deadline: Date? = nil,
        estimatedDuration: TimeInterval? = nil,
        startedAt: Date? = nil,
        accumulatedDuration: TimeInterval = 0
    ) {
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.deadline = deadline
        self.estimatedDuration = estimatedDuration
        self.startedAt = startedAt
        self.accumulatedDuration = accumulatedDuration
    }

    init(item: TodoItem) {
        self.init(
            isCompleted: item.isCompleted,
            createdAt: item.createdAt,
            deadline: item.deadline,
            estimatedDuration: item.estimatedDuration,
            startedAt: item.startedAt,
            accumulatedDuration: item.accumulatedDuration
        )
    }

    var hasDurationProgress: Bool {
        guard let estimatedDuration, estimatedDuration > 0 else { return false }
        return startedAt != nil || accumulatedDuration > 0
    }
}

enum ProgressCalculator {
    static func snapshot(for item: TodoItem, now: Date = .now) -> ProgressSnapshot {
        snapshot(for: ProgressInput(item: item), now: now)
    }

    static func snapshot(for input: ProgressInput, now: Date = .now) -> ProgressSnapshot {
        if input.isCompleted {
            return ProgressSnapshot(
                kind: .none,
                fraction: 1,
                remainingText: "完成",
                secondaryText: nil,
                isOverdue: false,
                accent: .accent,
                isPaused: false
            )
        }

        if input.hasDurationProgress, let duration = input.estimatedDuration {
            var snap = durationSnapshot(
                accumulated: input.accumulatedDuration,
                startedAt: input.startedAt,
                duration: duration,
                now: now
            )
            if let deadline = input.deadline {
                snap.secondaryText = deadlineSecondary(createdAt: input.createdAt, deadline: deadline, now: now)
            }
            return snap
        }

        if let deadline = input.deadline {
            return deadlineSnapshot(createdAt: input.createdAt, deadline: deadline, now: now)
        }

        return .empty
    }

    private static func durationSnapshot(
        accumulated: TimeInterval,
        startedAt: Date?,
        duration: TimeInterval,
        now: Date
    ) -> ProgressSnapshot {
        let segment = startedAt.map { now.timeIntervalSince($0) } ?? 0
        let elapsed = max(accumulated + segment, 0)
        let fraction = min(max(elapsed / duration, 0), 1)
        let remaining = duration - elapsed
        let overdue = remaining <= 0
        let paused = startedAt == nil && accumulated > 0

        let remainingText: String
        if overdue {
            remainingText = "已超时"
        } else if paused {
            remainingText = "已暂停 · 剩余 \(format(remaining))"
        } else {
            remainingText = "剩余 \(format(remaining))"
        }

        return ProgressSnapshot(
            kind: .duration,
            fraction: overdue ? 1 : fraction,
            remainingText: remainingText,
            secondaryText: nil,
            isOverdue: overdue,
            accent: overdue ? .overdue : .accent,
            isPaused: paused
        )
    }

    private static func deadlineSnapshot(
        createdAt: Date,
        deadline: Date,
        now: Date
    ) -> ProgressSnapshot {
        let total = deadline.timeIntervalSince(createdAt)
        let overdue = now >= deadline

        guard total > 0 else {
            return ProgressSnapshot(
                kind: .deadline,
                fraction: overdue ? 1 : 0,
                remainingText: overdue ? "已逾期" : "截止临近",
                secondaryText: nil,
                isOverdue: overdue,
                accent: overdue ? .overdue : .accent,
                isPaused: false
            )
        }

        let elapsed = now.timeIntervalSince(createdAt)
        let fraction = min(max(elapsed / total, 0), 1)
        let remaining = deadline.timeIntervalSince(now)

        return ProgressSnapshot(
            kind: .deadline,
            fraction: overdue ? 1 : fraction,
            remainingText: overdue ? "已逾期" : "剩余 \(format(remaining))",
            secondaryText: nil,
            isOverdue: overdue,
            accent: overdue ? .overdue : .accent,
            isPaused: false
        )
    }

    private static func deadlineSecondary(createdAt: Date, deadline: Date, now: Date) -> String {
        if now >= deadline {
            return "截止已逾期"
        }
        let remaining = deadline.timeIntervalSince(now)
        return "截止剩余 \(format(remaining))"
    }

    static func format(_ interval: TimeInterval) -> String {
        let totalSeconds = Int(max(interval, 0).rounded())
        let days = totalSeconds / 86_400
        let hours = (totalSeconds % 86_400) / 3_600
        let minutes = (totalSeconds % 3_600) / 60
        let seconds = totalSeconds % 60

        if days > 0 {
            return "\(days)天\(hours)小时"
        }
        if hours > 0 {
            return "\(hours)小时\(minutes)分"
        }
        if minutes > 0 {
            return "\(minutes)分\(seconds)秒"
        }
        return "\(seconds)秒"
    }
}
