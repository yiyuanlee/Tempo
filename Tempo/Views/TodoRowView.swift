import SwiftUI
import SwiftData

struct TodoRowView: View {
    let item: TodoItem
    var onToggleComplete: () -> Void

    @State private var checkScale: CGFloat = 1

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let snapshot = ProgressCalculator.snapshot(for: item, now: context.date)
            let barColor = TempoTheme.color(for: snapshot.accent)

            HStack(alignment: .top, spacing: 14) {
                Button(action: toggleComplete) {
                    Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 20, weight: .light))
                        .foregroundStyle(item.isCompleted ? TempoTheme.accent : TempoTheme.secondaryText)
                        .scaleEffect(checkScale)
                        .accessibilityLabel(item.isCompleted ? "标为未完成" : "标为完成")
                }
                .buttonStyle(.plain)
                .padding(.top, 2)

                VStack(alignment: .leading, spacing: 6) {
                    Text(item.title)
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(
                            item.isCompleted
                                ? TempoTheme.secondaryText
                                : TempoTheme.primaryText
                        )
                        .strikethrough(item.isCompleted, color: TempoTheme.secondaryText)

                    if let notes = item.notes, !notes.isEmpty {
                        Text(notes)
                            .font(.system(size: 13, weight: .regular))
                            .foregroundStyle(TempoTheme.secondaryText)
                            .lineLimit(2)
                    }

                    if snapshot.kind != .none || item.isCompleted {
                        Text(snapshot.remainingText)
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(
                                snapshot.isOverdue ? TempoTheme.overdue : TempoTheme.secondaryText
                            )

                        if let secondary = snapshot.secondaryText {
                            Text(secondary)
                                .font(.system(size: 11, weight: .regular))
                                .foregroundStyle(TempoTheme.secondaryText.opacity(0.85))
                        }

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
                        .accessibilityLabel("进度 \(Int((snapshot.fraction * 100).rounded()))%")
                    }
                }

                Spacer(minLength: 0)
            }
            .padding(.vertical, 14)
            .accessibilityElement(children: .combine)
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
