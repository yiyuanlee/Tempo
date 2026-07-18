import SwiftUI
import SwiftData

struct TodoRowView: View {
    let item: TodoItem
    var onToggleComplete: () -> Void

    @State private var checkScale: CGFloat = 1

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let snapshot = ProgressCalculator.snapshot(for: item, now: context.date)
            let barColor = ProgressCalculator.color(for: snapshot.accent)

            HStack(alignment: .top, spacing: 14) {
                Button(action: toggleComplete) {
                    Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 20, weight: .light))
                        .foregroundStyle(item.isCompleted ? TempoTheme.accent : TempoTheme.secondaryText)
                        .scaleEffect(checkScale)
                }
                .buttonStyle(.plain)
                .padding(.top, 2)

                VStack(alignment: .leading, spacing: 8) {
                    Text(item.title)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(
                            item.isCompleted
                                ? TempoTheme.secondaryText
                                : TempoTheme.primaryText
                        )
                        .strikethrough(item.isCompleted, color: TempoTheme.secondaryText)

                    if snapshot.kind != .none || item.isCompleted {
                        Text(snapshot.remainingText)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(
                                snapshot.isOverdue ? TempoTheme.overdue : TempoTheme.secondaryText
                            )

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(TempoTheme.track)
                                    .frame(height: 3)

                                Capsule()
                                    .fill(barColor.opacity(0.75))
                                    .frame(
                                        width: max(geo.size.width * snapshot.fraction, snapshot.fraction > 0 ? 4 : 0),
                                        height: 3
                                    )
                                    .animation(.easeInOut(duration: 0.35), value: snapshot.fraction)
                            }
                        }
                        .frame(height: 3)
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(.vertical, 14)
        }
    }

    private func toggleComplete() {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.7)) {
            checkScale = 1.18
        }
        onToggleComplete()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.75)) {
                checkScale = 1
            }
        }
    }
}
