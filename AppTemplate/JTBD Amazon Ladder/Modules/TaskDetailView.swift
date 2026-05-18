import SwiftUI
import SwiftData

// MARK: - Task Detail View (Screen 1)

struct TaskDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    
    let task: TaskModel
    
    @State private var showActionDetail = false
    @State private var showResultDetail = false
    @State private var showFeelingDetail = false
    @State private var showImpactDetail = false
    
    private let orange = Color(red: 1.0, green: 0.6, blue: 0.1)
    private let blue   = Color(red: 0.2, green: 0.55, blue: 1.0)
    private let purple = Color(red: 0.45, green: 0.35, blue: 0.85)
    
    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                // Nav
                ZStack {
                    Text(task.mainGoal)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "arrow.left")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(blue)
                        }
                        .buttonStyle(.plain)
                        Spacer()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 20)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        stepRow(
                            title: "Action",
                            isCompleted: task.didCompleteAction,
                            onTap: { showActionDetail = true }
                        )
                        stepRow(
                            title: "Result",
                            isCompleted: task.didCompleteResult,
                            onTap: { showResultDetail = true }
                        )
                        stepRow(
                            title: "Feeling",
                            isCompleted: task.didCompleteFeeling,
                            onTap: { showFeelingDetail = true }
                        )
                        stepRow(
                            title: "Impact",
                            isCompleted: task.didCompleteImpact,
                            onTap: { showImpactDetail = true }
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 120)
                }
            }
            .background(Color(UIColor.systemGroupedBackground))
        }
        .sheet(isPresented: $showActionDetail) {
            StepDetailView(
                taskTitle: task.mainGoal,
                stepTitle: "Action",
                isCompleted: task.didCompleteAction,
                completedDate: task.date,
                rating: Binding(
                    get: { task.actionRating.rawValue },
                    set: { task.actionRating = Rating(rawValue: $0) ?? .init(rawValue: 1)! }
                ),
                notes: Binding(
                    get: { task.actionNotes ?? "" },
                    set: { task.actionNotes = $0.isEmpty ? nil : $0 }
                ),
                didComplete: Binding(
                    get: { task.didCompleteAction },
                    set: { task.didCompleteAction = $0 }
                ),
                onSave: { try? context.save() }
            )
            .presentationDetents([.large])
        }
        .sheet(isPresented: $showResultDetail) {
            StepDetailView(
                taskTitle: task.mainGoal,
                stepTitle: "Result",
                isCompleted: task.didCompleteResult,
                completedDate: task.date,
                rating: Binding(
                    get: { task.resultRating.rawValue },
                    set: { task.resultRating = Rating(rawValue: $0) ?? .init(rawValue: 1)! }
                ),
                notes: Binding(
                    get: { task.resultNotes ?? "" },
                    set: { task.resultNotes = $0.isEmpty ? nil : $0 }
                ),
                didComplete: Binding(
                    get: { task.didCompleteResult },
                    set: { task.didCompleteResult = $0 }
                ),
                onSave: { try? context.save() }
            )
            .presentationDetents([.large])
        }
        .sheet(isPresented: $showFeelingDetail) {
            StepDetailView(
                taskTitle: task.mainGoal,
                stepTitle: "Feeling",
                isCompleted: task.didCompleteFeeling,
                completedDate: task.date,
                rating: Binding(
                    get: { task.feelingRating.rawValue },
                    set: { task.feelingRating = Rating(rawValue: $0) ?? .init(rawValue: 1)! }
                ),
                notes: Binding(
                    get: { task.feelingNotes ?? "" },
                    set: { task.feelingNotes = $0.isEmpty ? nil : $0 }
                ),
                didComplete: Binding(
                    get: { task.didCompleteFeeling },
                    set: { task.didCompleteFeeling = $0 }
                ),
                onSave: { try? context.save() }
            )
            .presentationDetents([.large])
        }
        .sheet(isPresented: $showImpactDetail) {
            StepDetailView(
                taskTitle: task.mainGoal,
                stepTitle: "Impact",
                isCompleted: task.didCompleteImpact,
                completedDate: task.date,
                rating: Binding(
                    get: { task.impactRating.rawValue },
                    set: { task.impactRating = Rating(rawValue: $0) ?? .init(rawValue: 1)! }
                ),
                notes: Binding(
                    get: { task.impactNotes ?? "" },
                    set: { task.impactNotes = $0.isEmpty ? nil : $0 }
                ),
                didComplete: Binding(
                    get: { task.didCompleteImpact },
                    set: { task.didCompleteImpact = $0 }
                ),
                onSave: { try? context.save() }
            )
            .presentationDetents([.large])
        }
    }
    
    // MARK: - Step Row
    
    private func stepRow(title: String, isCompleted: Bool, onTap: @escaping () -> Void) -> some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text(title)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.black)
                    
                    HStack(spacing: 6) {
                        Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(isCompleted ? blue : Color(UIColor.systemGray3))
                        Text(isCompleted ? "Completed" : "Not completed")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(isCompleted ? blue : Color(UIColor.systemGray))
                    }
                }
                
                Spacer()
                
                Text("Details")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color(UIColor.systemGray))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(Color(UIColor.systemGray5))
                    )
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Step Detail View (Screen 2)

struct StepDetailView: View {
    @Environment(\.dismiss) private var dismiss
    
    let taskTitle: String
    let stepTitle: String
    let isCompleted: Bool
    let completedDate: Date
    
    @Binding var rating: Int
    @Binding var notes: String
    @Binding var didComplete: Bool
    
    var onSave: () -> Void
    
    private let orange = Color(red: 1.0, green: 0.6, blue: 0.1)
    private let blue   = Color(red: 0.2, green: 0.55, blue: 1.0)
    private let purple = Color(red: 0.45, green: 0.35, blue: 0.85)
    
    private var formattedDate: String {
        let f = DateFormatter()
        f.dateFormat = "dd.MM.yyyy"
        return f.string(from: completedDate)
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                // Nav
                ZStack {
                    Text(taskTitle)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                    HStack {
                        Button { dismiss() } label: {
                            Image(systemName: "arrow.left")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(blue)
                        }
                        .buttonStyle(.plain)
                        Spacer()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 20)
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 24) {
                        // Step status card
                        HStack {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(stepTitle)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.black)
                                
                                HStack(spacing: 6) {
                                    Image(systemName: didComplete ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(didComplete ? blue : Color(UIColor.systemGray3))
                                    Text(didComplete ? "Completed" : "Not completed")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(didComplete ? blue : Color(UIColor.systemGray))
                                    
                                    if didComplete {
                                        Spacer()
                                        Text(formattedDate)
                                            .font(.system(size: 14))
                                            .foregroundColor(Color(UIColor.systemGray))
                                    }
                                }
                            }
                            Spacer()
                        }
                        .padding(16)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
                        
                        // Completed toggle
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Mark As Completed")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(purple)
                            
                            HStack(spacing: 0) {
                                completionSegment(label: "Not completed", value: false)
                                completionSegment(label: "Completed", value: true)
                            }
                            .background(Color(UIColor.systemGray6))
                            .cornerRadius(8)
                        }
                        
                        // Rating
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Rate The Difficulty From 1 To 5")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(purple)
                            
                            VStack(spacing: 8) {
                                Slider(value: Binding(
                                    get: { Double(rating) },
                                    set: { rating = Int($0.rounded()) }
                                ), in: 1...5, step: 1)
                                .tint(
                                    LinearGradient(
                                        colors: [orange, purple],
                                        startPoint: .leading, endPoint: .trailing
                                    )
                                )
                                
                                HStack {
                                    ForEach(1...5, id: \.self) { i in
                                        Text("\(i)")
                                            .font(.system(size: 12, weight: i == rating ? .bold : .regular))
                                            .foregroundColor(i == rating ? purple : Color(UIColor.systemGray3))
                                            .frame(maxWidth: .infinity)
                                    }
                                }
                            }
                        }
                        
                        // Notes
                        ZStack(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                                .foregroundColor(blue.opacity(0.4))
                            
                            TextEditor(text: $notes)
                                .font(.system(size: 15))
                                .scrollContentBackground(.hidden)
                                .frame(height: 120)
                                .padding(10)
                            
                            if notes.isEmpty {
                                Text("Write your notes here...")
                                    .font(.system(size: 15))
                                    .foregroundColor(Color(UIColor.placeholderText))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 18)
                                    .allowsHitTesting(false)
                            }
                        }
                        .frame(height: 140)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 120)
                }
            }
            .background(Color(UIColor.systemGroupedBackground))
            
            // Save button
            Button {
                onSave()
                dismiss()
            } label: {
                Text("Save")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [orange, Color(red: 0.85, green: 0.35, blue: 0.2)],
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )
                    )
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 20)
            .padding(.bottom, 28)
            .background(Color(UIColor.systemGroupedBackground).opacity(0.95))
        }
        .simultaneousGesture(
            TapGesture().onEnded {
                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            }
        )
    }
    
    private func completionSegment(label: String, value: Bool) -> some View {
        let isSelected = didComplete == value
        return Button {
            didComplete = value
        } label: {
            Text(label)
                .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? .black : Color(UIColor.systemGray))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 7)
                        .fill(isSelected ? Color.white : Color.clear)
                        .shadow(color: isSelected ? .black.opacity(0.12) : .clear, radius: 3, x: 0, y: 1)
                )
                .padding(2)
        }
        .buttonStyle(.plain)
    }
}
