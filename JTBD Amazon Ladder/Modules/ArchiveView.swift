import SwiftUI
import SwiftData

struct ArchiveView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \TaskModel.date, order: .reverse) private var tasks: [TaskModel]
    
    @State private var selectedTask: TaskModel? = nil
    
    private let orange = Color(red: 1.0, green: 0.6, blue: 0.1)
    private let blue   = Color(red: 0.2, green: 0.55, blue: 1.0)
    private let purple = Color(red: 0.45, green: 0.35, blue: 0.85)
    
    private var completed: [TaskModel] {
        tasks.filter { $0.didCompleteGoal }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Archive")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(orange)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 55.fitH)
            .padding(.bottom, 12)
            
            // White card
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.white)
                
                if completed.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(completed) { task in
                            taskCard(task)
                                .listRowInsets(EdgeInsets(top: 7, leading: 20, bottom: 7, trailing: 20))
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .onTapGesture { selectedTask = task }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button {
                                        context.delete(task)
                                        try? context.save()
                                    } label: {
                                        Image(.delBtn)
                                    }
                                    .tint(.clear)

                                }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .padding(.top, 8)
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
        .sheet(item: $selectedTask) { task in
            TaskDetailView(task: task)
                .presentationDetents([.large])
        }
    }
    
    // MARK: - Task Card
    
    private func taskCard(_ task: TaskModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(task.mainGoal)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.black)
            
            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(blue)
                Text("Completed")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(blue)
            }
            
            // Progress bar (always 4/4 since completed)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(UIColor.systemGray5))
                        .frame(height: 10)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.2, green: 0.85, blue: 1.0), purple],
                                startPoint: .leading, endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width, height: 10)
                }
            }
            .frame(height: 10)
            
            HStack {
                Spacer()
                Text("4/4")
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
            Text("Your completed goals will be here")
                .font(.system(size: 15))
                .foregroundColor(Color(UIColor.systemGray))
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}
