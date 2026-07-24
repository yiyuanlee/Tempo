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
    var isOverdue: Bool
    var accent: ProgressAccent

    static let empty = ProgressSnapshot(
        kind: .none,
        fraction: 0,
        remainingText: "",
        isOverdue: false,
        accent: .none
    )
}

/// Pure time-progress input — free of SwiftUI and persistence types.
struct ProgressInput: Equatable {
    var isCompleted: Bool
    var createdAt: Date
    var deadline: Date?
    var estimatedDuration: TimeInterval?
    var startedAt: Date?

    init(
        isCompleted: Bool,
        createdAt: Date,
        deadline: Date? = nil,
        estimatedDuration: TimeInterval? = nil,
        startedAt: Date? = nil
    ) {
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.deadline = deadline
        self.estimatedDuration = estimatedDuration
        self.startedAt = startedAt
    }

    init(item: TodoItem) {
        self.init(
            isCompleted: item.isCompleted,
            createdAt: item.createdAt,
            deadline: item.deadline,
            estimatedDuration: item.estimatedDuration,
            startedAt: item.startedAt
        )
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
                isOverdue: false,
                accent: .accent
            )
        }

        if let duration = input.estimatedDuration,
           duration > 0,
           let startedAt = input.startedAt {
            return durationSnapshot(startedAt: startedAt, duration: duration, now: now)
        }

        if let deadline = input.deadline {
            return deadlineSnapshot(createdAt: input.createdAt, deadline: deadline, now: now)
        }

        return .empty
    }

    private static func durationSnapshot(
        startedAt: Date,
        duration: TimeInterval,
        now: Date
    ) -> ProgressSnapshot {
        let elapsed = now.timeIntervalSince(startedAt)
        let fraction = min(max(elapsed / duration, 0), 1)
        let remaining = duration - elapsed
        let overdue = remaining <= 0

        return ProgressSnapshot(
            kind: .duration,
            fraction: overdue ? 1 : fraction,
            remainingText: overdue ? "已超时" : "剩余 \(format(remaining))",
            isOverdue: overdue,
            accent: overdue ? .overdue : .accent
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
                isOverdue: overdue,
                accent: overdue ? .overdue : .accent
            )
        }

        let elapsed = now.timeIntervalSince(createdAt)
        let fraction = min(max(elapsed / total, 0), 1)
        let remaining = deadline.timeIntervalSince(now)

        return ProgressSnapshot(
            kind: .deadline,
            fraction: overdue ? 1 : fraction,
            remainingText: overdue ? "已逾期" : "剩余 \(format(remaining))",
            isOverdue: overdue,
            accent: overdue ? .overdue : .accent
        )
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
