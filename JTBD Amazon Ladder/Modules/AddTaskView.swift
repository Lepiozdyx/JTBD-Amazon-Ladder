import SwiftUI
import SwiftData

// MARK: - Default step descriptions

private let defaultActionDesc   = "What Is The Minimum Action You Can Take?"
private let defaultResultDesc   = "What Practical Result Will This Achieve?"
private let defaultFeelingDesc  = "How Do You Want To Feel?"
private let defaultImpactDesc   = "Who Will Notice The Changes And How?"

// MARK: - Add Task View

struct AddTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    var editingTask: TaskModel? = nil
    
    // Main goal
    @State private var mainGoal = ""
    
    // Step titles (what user answers)
    @State private var actionTitle   = ""
    @State private var resultTitle   = ""
    @State private var feelingTitle  = ""
    @State private var impactTitle   = ""
    
    // Step descriptions (custom questions, default if not edited)
    @State private var actionDesc   = defaultActionDesc
    @State private var resultDesc   = defaultResultDesc
    @State private var feelingDesc  = defaultFeelingDesc
    @State private var impactDesc   = defaultImpactDesc
    
    @State private var showEditSteps = false
    
    private let orange = Color(red: 1.0, green: 0.6, blue: 0.1)
    private let purple = Color(red: 0.45, green: 0.35, blue: 0.85)
    
    private var isEditing: Bool { editingTask != nil }
    private var navTitle: String { isEditing ? "Edit Goal" : "Enter Your Main Goal" }
    private var saveTitle: String { isEditing ? "Save Changes" : "Save The Stairs" }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                // Nav
                HStack(spacing: 10) {
                    Button { dismiss() } label: {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(purple)
                    }
                    .buttonStyle(.plain)
                    
                    Text(navTitle)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(purple)
                    
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 12)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        // Main goal field
                        TextField("e.g. Feel Healthy", text: $mainGoal)
                            .font(.system(size: 16))
                            .padding(14)
                            .background(Color(UIColor.systemGray6))
                            .cornerRadius(10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                            )
                        
                        // Step cards
                        stepCard(
                            title: "Action",
                            description: actionDesc,
                            placeholder: "Your answer...",
                            text: $actionTitle
                        )
                        stepCard(
                            title: "Result",
                            description: resultDesc,
                            placeholder: "Your answer...",
                            text: $resultTitle
                        )
                        stepCard(
                            title: "Feeling",
                            description: feelingDesc,
                            placeholder: "Your answer...",
                            text: $feelingTitle
                        )
                        stepCard(
                            title: "Impact",
                            description: impactDesc,
                            placeholder: "Your answer...",
                            text: $impactTitle
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 140)
                }
            }
            .background(Color(UIColor.systemGroupedBackground))
            
            // Bottom buttons
            VStack(spacing: 12) {
                HStack {
                    Spacer()
                    Button {
                        showEditSteps = true
                    } label: {
                        Text("Edit Steps")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(red: 0.85, green: 0.3, blue: 0.7), purple],
                                            startPoint: .leading, endPoint: .trailing
                                        )
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
                
                Button {
                    saveTask()
                } label: {
                    Text(saveTitle)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [orange, Color(red: 0.85, green: 0.3, blue: 0.4)],
                                        startPoint: .leading, endPoint: .trailing
                                    )
                                )
                        )
                }
                .buttonStyle(.plain)
                .disabled(mainGoal.trimmingCharacters(in: .whitespaces).isEmpty)
                .opacity(mainGoal.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
            .background(
                Color(UIColor.systemGroupedBackground)
                    .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: -4)
            )
        }
        .hideKeyboardOnTap()
        .onAppear {
            guard let t = editingTask else { return }
            mainGoal     = t.mainGoal
            actionTitle  = t.actionStepTitle
            resultTitle  = t.resultStepTitle
            feelingTitle = t.feelingStepTitle
            impactTitle  = t.impactStepTitle
            actionDesc   = t.actionStepDescription
            resultDesc   = t.resultStepDescription
            feelingDesc  = t.feelingStepDescription
            impactDesc   = t.impactStepDescription
        }
        .sheet(isPresented: $showEditSteps) {
            EditStepsView(
                actionDesc:  $actionDesc,
                resultDesc:  $resultDesc,
                feelingDesc: $feelingDesc,
                impactDesc:  $impactDesc
            )
            .presentationDetents([.large])
        }
    }
    
    // MARK: - Step Card
    
    private func stepCard(title: String, description: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            Text(description)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(purple)
                .fixedSize(horizontal: false, vertical: true)
            
            TextField(placeholder, text: text)
                .font(.system(size: 15))
                .padding(12)
                .background(Color(UIColor.systemGray6))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.blue.opacity(0.25), lineWidth: 1)
                )
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
    
    // MARK: - Save
    
    private func saveTask() {
        let trimmed = mainGoal.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        
        if let task = editingTask {
            // Update existing
            task.mainGoal              = trimmed
            task.actionStepTitle       = actionTitle
            task.actionStepDescription = actionDesc
            task.resultStepTitle       = resultTitle
            task.resultStepDescription = resultDesc
            task.feelingStepTitle      = feelingTitle
            task.feelingStepDescription = feelingDesc
            task.impactStepTitle       = impactTitle
            task.impactStepDescription = impactDesc
            try? context.save()
        } else {
            // Create new
            let task = TaskModel(
                mainGoal: trimmed,
                actionStepDescription: actionDesc,
                actionStepTitle: actionTitle,
                didCompleteAction: false,
                actionRating: Rating(rawValue: 1)!,
                resultStepDescription: resultDesc,
                resultStepTitle: resultTitle,
                didCompleteResult: false,
                resultRating: Rating(rawValue: 1)!,
                feelingStepDescription: feelingDesc,
                feelingStepTitle: feelingTitle,
                didCompleteFeeling: false,
                feelingRating: Rating(rawValue: 1)!,
                impactStepDescription: impactDesc,
                impactStepTitle: impactTitle,
                didCompleteImpact: false,
                impactRating: Rating(rawValue: 1)!,
                didCompleteGoal: false
            )
            context.insert(task)
        }
        dismiss()
    }
}

// MARK: - Edit Steps View

struct EditStepsView: View {
    @Environment(\.dismiss) private var dismiss
    
    @Binding var actionDesc:  String
    @Binding var resultDesc:  String
    @Binding var feelingDesc: String
    @Binding var impactDesc:  String
    
    private let purple = Color(red: 0.45, green: 0.35, blue: 0.85)
    
    var body: some View {
        VStack(spacing: 0) {
            // Nav
            HStack(spacing: 10) {
                Button { dismiss() } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(purple)
                }
                .buttonStyle(.plain)
                
                Text("Write Your Own Question For Each Step.")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(purple)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 16)
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    editStepCard(title: "Action",  text: $actionDesc,  placeholder: "What is the minimum action you can take?")
                    editStepCard(title: "Result",  text: $resultDesc,  placeholder: "What practical result will this achieve?")
                    editStepCard(title: "Feeling", text: $feelingDesc, placeholder: "How do you want to feel?")
                    editStepCard(title: "Impact",  text: $impactDesc,  placeholder: "Who will notice the changes and how?")
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
            
            Button {
                dismiss()
            } label: {
                Text("Save Steps")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 36)
                    .padding(.vertical, 14)
                    .background(
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 0.85, green: 0.3, blue: 0.7), purple],
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )
                    )
            }
            .buttonStyle(.plain)
            .padding(.bottom, 32)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.trailing, 20)
        }
        .background(Color(UIColor.systemGroupedBackground))
        .hideKeyboardOnTap()
    }
    
    private func editStepCard(title: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.black)
            
            TextField(placeholder, text: text, axis: .vertical)
                .font(.system(size: 15))
                .lineLimit(2...4)
                .padding(12)
                .background(Color(UIColor.systemGray6))
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.blue.opacity(0.25), lineWidth: 1)
                )
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
    }
}
