import SwiftUI
import SwiftData

struct AddEditTodoView: View {
    enum Mode {
        case add
        case edit(TodoItem)
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let mode: Mode

    @State private var title: String = ""
    @State private var notes: String = ""
    @State private var hasDeadline = false
    @State private var deadline: Date = Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now
    @State private var hasDuration = false
    @State private var durationMinutes: Int = 30
    @State private var isStarted = false
    @State private var errorMessage: String?

    private var repository: TodoRepository {
        TodoRepository(context: modelContext)
    }

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    private var navigationTitle: String {
        isEditing ? "编辑" : "新建"
    }

    /// Allow past dates when editing an already-overdue item.
    private var deadlineRange: PartialRangeFrom<Date> {
        if case .edit(let item) = mode, let existing = item.deadline, existing < Date() {
            return existing...
        }
        return Date()...
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("标题", text: $title)
                        .foregroundStyle(TempoTheme.primaryText)

                    TextField("备注（可选）", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                        .foregroundStyle(TempoTheme.primaryText)
                }
                .listRowBackground(TempoTheme.backgroundBottom)

                Section("截止时间") {
                    Toggle("设置截止日期", isOn: $hasDeadline)
                        .tint(TempoTheme.accent)
                        .foregroundStyle(TempoTheme.primaryText)

                    if hasDeadline {
                        DatePicker(
                            "截止",
                            selection: $deadline,
                            in: deadlineRange,
                            displayedComponents: [.date, .hourAndMinute]
                        )
                        .foregroundStyle(TempoTheme.primaryText)
                        .tint(TempoTheme.accent)
                    }
                }
                .listRowBackground(TempoTheme.backgroundBottom)

                Section("预估耗时") {
                    Toggle("设置预估耗时", isOn: $hasDuration)
                        .tint(TempoTheme.accent)
                        .foregroundStyle(TempoTheme.primaryText)

                    if hasDuration {
                        Stepper(
                            "\(durationMinutes) 分钟",
                            value: $durationMinutes,
                            in: 5...24 * 60,
                            step: 5
                        )
                        .foregroundStyle(TempoTheme.primaryText)

                        if isEditing {
                            Toggle("正在计时", isOn: $isStarted)
                                .tint(TempoTheme.accent)
                                .foregroundStyle(TempoTheme.primaryText)
                        }
                    }
                }
                .listRowBackground(TempoTheme.backgroundBottom)
            }
            .scrollContentBackground(.hidden)
            .background(TempoTheme.backgroundGradient.ignoresSafeArea())
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                        .foregroundStyle(TempoTheme.secondaryText)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .foregroundStyle(TempoTheme.accent)
                }
            }
            .toolbarBackground(TempoTheme.backgroundTop, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .alert("无法保存", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("好", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
            .onAppear(perform: hydrate)
        }
    }

    private func hydrate() {
        guard case .edit(let item) = mode else { return }
        title = item.title
        notes = item.notes ?? ""
        hasDeadline = item.deadline != nil
        deadline = item.deadline ?? deadline
        hasDuration = item.estimatedDuration != nil
        if let duration = item.estimatedDuration {
            durationMinutes = max(5, Int((duration / 60).rounded()))
        }
        isStarted = item.isTimerRunning
    }

    private func save() {
        let draft = TodoDraft(
            title: title,
            notes: notes,
            deadline: hasDeadline ? deadline : nil,
            estimatedDuration: hasDuration ? TimeInterval(durationMinutes * 60) : nil,
            isStarted: hasDuration && isStarted
        )

        do {
            switch mode {
            case .add:
                try repository.add(draft)
            case .edit(let item):
                try repository.update(item, with: draft)
            }
            dismiss()
        } catch let error as TodoRepositoryError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
