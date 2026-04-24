import SwiftUI
import SwiftData

// MARK: - Filter

enum DashboardFilter: String, CaseIterable {
    case all = "All"
    case active = "Active"
    case completed = "Completed"
}

// MARK: - Dashboard View

struct DashboardView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \TaskModel.date, order: .reverse) private var tasks: [TaskModel]
    
    @State private var filter: DashboardFilter = .all
    @State private var showAddTask = false
    @State private var selectedTask: TaskModel? = nil
    @State private var editingTask: TaskModel? = nil
    
    private let orange = Color(red: 1.0, green: 0.6, blue: 0.1)
    private let purple = Color(red: 0.45, green: 0.35, blue: 0.85)
    
    private var filtered: [TaskModel] {
        switch filter {
        case .all:       return tasks
        case .active:    return tasks.filter { !$0.didCompleteGoal }
        case .completed: return tasks.filter { $0.didCompleteGoal }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Dashboard")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(orange)
                Spacer()
                Button {
                    showAddTask = true
                } label: {
                    ZStack {
                        Circle()
                            .fill(orange)
                            .frame(width: 44, height: 44)
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 55.fitH)
            .padding(.bottom, 12)
            
            // White card body
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.white)
                
                VStack(spacing: 0) {
                    // Filter tabs
                    HStack(spacing: 20) {
                        ForEach(DashboardFilter.allCases, id: \.self) { f in
                            filterTab(f)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 12)
                    
                    if filtered.isEmpty {
                        emptyState
                    } else {
                        List {
                            ForEach(filtered) { task in
                                taskCard(task)
                                    .listRowInsets(EdgeInsets(top: 7, leading: 20, bottom: 7, trailing: 20))
                                    .listRowSeparator(.hidden)
                                    .listRowBackground(Color.clear)
                                    .onTapGesture { selectedTask = task }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        Button {
                                            context.delete(task)
                                            try? context.save()
                                        } label: {
                                            Image(.delBtn)
                                        }
                                        .tint(.clear)
                                        
                                        Button {
                                            editingTask = task
                                        } label: {
                                            Image(.editBtn)
                                        }
                                        .tint(.clear)
                                    }
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        .padding(.bottom, 80)
                    }
                }
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .background(
            LinearGradient(
                colors: [Color(red: 0.18, green: 0.48, blue: 0.92), Color(red: 0.10, green: 0.32, blue: 0.78)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .sheet(isPresented: $showAddTask) {
            AddTaskView()
                .presentationDetents([.large])
        }
        .sheet(item: $selectedTask) { task in
            TaskDetailView(task: task)
                .presentationDetents([.large])
        }
        .sheet(item: $editingTask) { task in
            AddTaskView(editingTask: task)
                .presentationDetents([.large])
        }
    }
    
    // MARK: - Filter Tab
    
    private func filterTab(_ f: DashboardFilter) -> some View {
        let isSelected = filter == f
        return Button {
            filter = f
        } label: {
            Text(f.rawValue)
                .font(.system(size: 16, weight: isSelected ? .bold : .medium))
                .foregroundColor(isSelected ? .black : purple)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Task Card
    
    private func taskCard(_ task: TaskModel) -> some View {
        let completed = completedCount(task)
        let total = 4
        let progress = Double(completed) / Double(total)
        
        return VStack(alignment: .leading, spacing: 8) {
            Text(task.mainGoal)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.black)
            
            HStack(spacing: 8) {
                statusIcon(task)
                Text(statusText(task))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(statusColor(task))
            }
            
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(UIColor.systemGray5))
                        .frame(height: 10)
                    
                    if progress > 0 {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(progressGradient(task))
                            .frame(width: geo.size.width * progress, height: 10)
                    }
                }
            }
            .frame(height: 10)
            
            HStack {
                Spacer()
                Text("\(completed)/\(total)")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color(UIColor.systemGray))
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.07), radius: 8, x: 0, y: 2)
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: 10) {
            Spacer()
            Text("Nothing here yet")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(orange)
            Text("Click \"+\" to add a goal")
                .font(.system(size: 15))
                .foregroundColor(Color(UIColor.systemGray))
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Helpers
    
    private func completedCount(_ task: TaskModel) -> Int {
        [task.didCompleteAction, task.didCompleteResult, task.didCompleteFeeling, task.didCompleteImpact]
            .filter { $0 }.count
    }
    
    private func statusText(_ task: TaskModel) -> String {
        if task.didCompleteGoal { return "Completed" }
        let count = completedCount(task)
        if count == 0 { return "Draft" }
        return "In Progress"
    }
    
    private func statusColor(_ task: TaskModel) -> Color {
        if task.didCompleteGoal { return Color(red: 0.2, green: 0.6, blue: 1.0) }
        let count = completedCount(task)
        if count == 0 { return .red.opacity(0.8) }
        return orange
    }
    
    @ViewBuilder
    private func statusIcon(_ task: TaskModel) -> some View {
        if task.didCompleteGoal {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(Color(red: 0.2, green: 0.6, blue: 1.0))
        } else if completedCount(task) == 0 {
            Image(systemName: "paperclip.circle.fill")
                .foregroundColor(.red.opacity(0.8))
        } else {
            Image(systemName: "pencil.circle.fill")
                .foregroundColor(orange)
        }
    }
    
    private func progressGradient(_ task: TaskModel) -> LinearGradient {
        if task.didCompleteGoal {
            return LinearGradient(
                colors: [Color(red: 0.2, green: 0.85, blue: 1.0), Color(red: 0.45, green: 0.35, blue: 0.85)],
                startPoint: .leading, endPoint: .trailing
            )
        }
        return LinearGradient(
            colors: [orange, Color(red: 0.45, green: 0.35, blue: 0.85)],
            startPoint: .leading, endPoint: .trailing
        )
    }
}
