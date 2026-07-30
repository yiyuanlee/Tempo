import SwiftUI
import SwiftData

extension UUID: @retroactive Identifiable {
    public var id: UUID { self }
}

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: [
        SortDescriptor(\TodoItem.isCompleted),
        SortDescriptor(\TodoItem.sortOrder, order: .reverse),
        SortDescriptor(\TodoItem.createdAt, order: .reverse)
    ]) private var items: [TodoItem]

    @State private var showingAdd = false
    @State private var editingItemID: UUID?
    @State private var appeared = false
    @State private var errorMessage: String?
    @State private var editMode: EditMode = .inactive

    private var repository: TodoRepository {
        TodoRepository(context: modelContext)
    }

    private var openItems: [TodoItem] {
        items.filter { !$0.isCompleted }
    }

    private var completedItems: [TodoItem] {
        items.filter(\.isCompleted)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                TempoTheme.backgroundGradient
                    .ignoresSafeArea()

                if items.isEmpty {
                    EmptyStateView()
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 8)
                } else {
                    List {
                        if !openItems.isEmpty {
                            Section {
                                ForEach(openItems, id: \.id) { item in
                                    row(for: item)
                                }
                                .onMove(perform: moveOpenItems)
                            } header: {
                                sectionHeader("进行中")
                            }
                        }

                        if !completedItems.isEmpty {
                            Section {
                                ForEach(completedItems, id: \.id) { item in
                                    row(for: item)
                                }
                            } header: {
                                sectionHeader("已完成")
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .environment(\.editMode, $editMode)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 10)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    if !openItems.isEmpty {
                        Button(editMode == .active ? "完成" : "排序") {
                            withAnimation {
                                editMode = editMode == .active ? .inactive : .active
                            }
                        }
                        .font(.system(size: 15, weight: .regular))
                        .foregroundStyle(TempoTheme.secondaryText)
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text("Tempo")
                        .font(.system(size: 28, weight: .light))
                        .tracking(4)
                        .foregroundStyle(TempoTheme.primaryText)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .light))
                            .foregroundStyle(TempoTheme.accent)
                    }
                    .accessibilityLabel("新建待办")
                }
            }
            .toolbarBackground(TempoTheme.backgroundTop.opacity(0.92), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .sheet(isPresented: $showingAdd) {
                AddEditTodoView(mode: .add)
            }
            .sheet(item: $editingItemID) { id in
                if let item = items.first(where: { $0.id == id }) {
                    AddEditTodoView(mode: .edit(item))
                } else {
                    NavigationStack {
                        Text("事项不存在")
                            .foregroundStyle(TempoTheme.secondaryText)
                            .toolbar {
                                ToolbarItem(placement: .cancellationAction) {
                                    Button("关闭") { editingItemID = nil }
                                }
                            }
                    }
                }
            }
            .alert("无法完成操作", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("好", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
            .onAppear {
                withAnimation(.easeOut(duration: 0.45)) {
                    appeared = true
                }
            }
        }
    }

    @ViewBuilder
    private func row(for item: TodoItem) -> some View {
        TodoRowView(item: item) {
            withAnimation(.easeInOut(duration: 0.25)) {
                perform { try repository.toggleCompletion(item) }
            }
        }
        .listRowBackground(Color.clear)
        .listRowSeparatorTint(TempoTheme.divider)
        .contentShape(Rectangle())
        .onTapGesture {
            guard editMode == .inactive else { return }
            editingItemID = item.id
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                delete(item)
            } label: {
                Label("删除", systemImage: "trash")
            }
        }
        .swipeActions(edge: .leading, allowsFullSwipe: false) {
            if !item.isCompleted {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        perform { try repository.complete(item) }
                    }
                } label: {
                    Label("完成", systemImage: "checkmark")
                }
                .tint(TempoTheme.accent)

                if item.estimatedDuration != nil {
                    if item.isTimerRunning {
                        Button {
                            perform { try repository.pause(item) }
                        } label: {
                            Label("暂停", systemImage: "pause.fill")
                        }
                        .tint(TempoTheme.secondaryText)
                    } else {
                        Button {
                            perform { try repository.start(item) }
                        } label: {
                            Label(item.accumulatedDuration > 0 ? "继续" : "开始", systemImage: "play.fill")
                        }
                        .tint(TempoTheme.secondaryText)
                    }
                }
            }
        }
        .contextMenu {
            if !item.isCompleted, item.estimatedDuration != nil {
                if item.isTimerRunning {
                    Button("暂停") {
                        perform { try repository.pause(item) }
                    }
                } else {
                    Button(item.accumulatedDuration > 0 ? "继续" : "开始") {
                        perform { try repository.start(item) }
                    }
                }
            }
            Button(item.isCompleted ? "标为未完成" : "标为完成") {
                perform { try repository.toggleCompletion(item) }
            }
            Button("编辑") {
                editingItemID = item.id
            }
            Button("删除", role: .destructive) {
                delete(item)
            }
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 12, weight: .regular))
            .tracking(1.5)
            .foregroundStyle(TempoTheme.secondaryText)
            .textCase(nil)
    }

    private func delete(_ item: TodoItem) {
        withAnimation(.easeInOut(duration: 0.2)) {
            perform { try repository.delete(item) }
        }
    }

    private func moveOpenItems(from source: IndexSet, to destination: Int) {
        perform {
            try repository.moveOpenItems(openItems, from: source, to: destination)
        }
    }

    private func perform(_ action: () throws -> Void) {
        do {
            try action()
        } catch let error as TodoRepositoryError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
