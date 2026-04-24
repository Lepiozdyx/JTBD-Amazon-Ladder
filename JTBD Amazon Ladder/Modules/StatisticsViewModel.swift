import SwiftUI
import SwiftData
import Combine

final class StatisticsViewModel: ObservableObject {
    @Published var tasks: [TaskModel] = []
    
    init(tasks: [TaskModel]) {
        self.tasks = tasks
    }
    
    // MARK: - Metrics
    
    var completionRate: Int {
        guard !tasks.isEmpty else { return 0 }
        let completed = tasks.filter { $0.didCompleteGoal }.count
        return Int((Double(completed) / Double(tasks.count)) * 100)
    }
    
    private var impactAvg: Double { averageRating(\.impactRating) }
    private var feelingAvg: Double { averageRating(\.feelingRating) }
    private var actionAvg: Double { averageRating(\.actionRating) }
    
    var hardestStep: String {
        guard !tasks.isEmpty else { return "—" }
        let dict = ["Impact": impactAvg, "Feeling": feelingAvg, "Action": actionAvg]
        return dict.max(by: { $0.value < $1.value })?.key ?? "—"
    }
    
    var hardestScore: Int {
        guard !tasks.isEmpty else { return 0 }
        return Int(round(max(impactAvg, feelingAvg, actionAvg)))
    }
    
    var monthlyCompleted: [Int] {
        var result = Array(repeating: 0, count: 12)
        let calendar = Calendar.current
        for task in tasks where task.didCompleteGoal {
            let month = calendar.component(.month, from: task.date) - 1
            result[month] += 1
        }
        return result
    }
    
    var distribution: [(String, Double)] {
        guard !tasks.isEmpty else { return [("Impact", 0), ("Feeling", 0), ("Action", 0)] }
        let impact = impactAvg
        let feeling = feelingAvg
        let action = actionAvg
        let sum = impact + feeling + action
        guard sum > 0 else { return [("Impact", 0), ("Feeling", 0), ("Action", 0)] }
        return [("Impact", impact / sum), ("Feeling", feeling / sum), ("Action", action / sum)]
    }
    
    private func averageRating(_ keyPath: KeyPath<TaskModel, Rating>) -> Double {
        guard !tasks.isEmpty else { return 0 }
        return tasks.map { Double($0[keyPath: keyPath].rawValue) }.reduce(0, +) / Double(tasks.count)
    }
}

struct StatisticsView: View {
    @Query private var tasks: [TaskModel]
    @StateObject private var vm = StatisticsViewModel(tasks: [])
    
    // Same DS colors as Dashboard
    private let orange = Color(red: 1.0, green: 0.6, blue: 0.1)
    private let purple = Color(red: 0.45, green: 0.35, blue: 0.85)
    
    var body: some View {
        VStack(spacing: 0) {
            // Header (outside scroll)
            HStack {
                Text("Statistics")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(orange)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 55.fitH)
            .padding(.bottom, 12)
            
            // White body card
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color.white)
                
                ScrollView(showsIndicators: false) {
                    if vm.tasks.isEmpty {
                        emptyState
                    } else {
                        VStack(spacing: 14) {
                            topCards
                            monthlyCard
                            distributionCard
                            Spacer(minLength: 100.fitH)
                        }
                        .padding(.horizontal, 14)
                        .padding(.top, 14)
                        .padding(.bottom, 90)
                    }
                }
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .background(
            LinearGradient(
                colors: [Color(red: 0.18, green: 0.48, blue: 0.92), Color(red: 0.10, green: 0.32, blue: 0.78)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .onAppear { vm.tasks = tasks }
        .onChange(of: tasks) { _, newValue in
            vm.tasks = newValue
        }
    }
}

// MARK: - Sections
private extension StatisticsView {
    var emptyState: some View {
        VStack(spacing: 8) {
            Spacer().frame(height: 120)
            
            Text("No data yet")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(orange)
            
            Text("Create tasks to see your statistics.")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
            
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
        .padding(.top, 20)
        .padding(.bottom, 120)
    }
    
    var topCards: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                // Hardest step
                VStack(alignment: .leading, spacing: 3) {
                    Text(vm.hardestStep)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("The most difficult step")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white.opacity(0.95))
                }
                .frame(maxWidth: .infinity, minHeight: 78, alignment: .leading)
                .padding(.horizontal, 14)
                .background(
                    LinearGradient(
                        colors: [Color(red: 0.97, green: 0.42, blue: 0.26), Color(red: 0.83, green: 0.19, blue: 0.18)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 18))
                
                // Score badge
                VStack(alignment: .leading, spacing: 4) {
                    Text("Difficulty of passing")
                        .font(.system(size: 12))
                        .foregroundColor(.black.opacity(0.8))
                        .lineLimit(2)
                    
                    HStack(spacing: 0) {
                        Text("\(vm.hardestScore)")
                            .font(.system(size: 29, weight: .bold))
                            .foregroundColor(orange)
                        Text("/5")
                            .font(.system(size: 29, weight: .bold))
                            .foregroundColor(.black.opacity(0.75))
                    }
                }
                .padding(.horizontal, 10)
                .frame(width: 112, alignment: .leading)
                .frame(minHeight: 78)
                .background(Color(UIColor.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
            }
            
            // Completed card
            HStack(spacing: 12) {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.2, green: 0.85, blue: 1.0), purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 46, height: 46)
                    .overlay(
                        Image(systemName: "checkmark")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                    )
                
                VStack(alignment: .leading, spacing: 0) {
                    Text("Completed")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundColor(Color(red: 0.62, green: 0.62, blue: 1.0))
                    
                    Text("\(vm.completionRate)%")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.white)
                }
                
                Spacer()
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 104)
            .background(Color(red: 0.18, green: 0.21, blue: 0.45))
            .clipShape(RoundedRectangle(cornerRadius: 22))
            .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 3)
        }
    }
    
    var monthlyCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("COMPLETED GOALS BY MONTH")
                .font(.system(size: 16, weight: .heavy))
                .foregroundColor(.black.opacity(0.9))
            
            MonthlyBarChart(values: vm.monthlyCompleted)
                .frame(height: 208)
        }
        .padding(14)
        .background(Color(UIColor.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    var distributionCard: some View {
        let dist = vm.distribution
        
        return VStack(alignment: .leading, spacing: 16) {
            Text("Distribution of difficulty by levels")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.black.opacity(0.9))
            
            ZStack {
                DonutSegment(start: 0.00, end: dist[0].1, color: Color(red: 0.35, green: 0.41, blue: 0.82))
                DonutSegment(start: dist[0].1, end: dist[0].1 + dist[1].1, color: Color(red: 0.48, green: 0.53, blue: 0.89))
                DonutSegment(start: dist[0].1 + dist[1].1, end: 1.0, color: Color(red: 0.93, green: 0.47, blue: 0.76))
            }
            .frame(width: 152, height: 152)
            .frame(maxWidth: .infinity)
            
            HStack(spacing: 18) {
                legend("Impact", Color(red: 0.35, green: 0.41, blue: 0.82), Int(dist[0].1 * 100))
                legend("Feeling", Color(red: 0.48, green: 0.53, blue: 0.89), Int(dist[1].1 * 100))
                legend("Action", Color(red: 0.93, green: 0.47, blue: 0.76), Int(dist[2].1 * 100))
            }
        }
        .padding(14)
        .background(Color(UIColor.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    func legend(_ title: String, _ color: Color, _ value: Int) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(spacing: 6) {
                Circle().fill(color).frame(width: 8, height: 8)
                Text(title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.black.opacity(0.68))
            }
            Text("\(value)%")
                .font(.system(size: 12))
                .foregroundColor(.black.opacity(0.55))
                .padding(.leading, 14)
        }
    }
}

// MARK: - Components
private struct MonthlyBarChart: View {
    let values: [Int]
    private let months = ["Jan", "Feb", "Mar", "Apr", "May", "June", "July", "Aug", "Sep", "Oct", "Now", "Dec"]
    private let maxY = 5
    
    var body: some View {
        GeometryReader { geo in
            let chartH: CGFloat = 168
            let leftPad: CGFloat = 26
            let chartW = geo.size.width - leftPad - 4
            
            VStack(alignment: .leading, spacing: 6) {
                ZStack(alignment: .topLeading) {
                    // Grid
                    Path { p in
                        for i in 0...maxY {
                            let y = chartH * (1 - CGFloat(i) / CGFloat(maxY))
                            p.move(to: CGPoint(x: leftPad, y: y))
                            p.addLine(to: CGPoint(x: leftPad + chartW, y: y))
                        }
                        for i in 0...12 {
                            let x = leftPad + (chartW / 12) * CGFloat(i)
                            p.move(to: CGPoint(x: x, y: 0))
                            p.addLine(to: CGPoint(x: x, y: chartH))
                        }
                    }
                    .stroke(Color.black.opacity(0.22), lineWidth: 1)
                    
                    // y labels
                    VStack(alignment: .trailing, spacing: 0) {
                        ForEach((0...maxY).reversed(), id: \.self) { v in
                            Text("\(v)")
                                .font(.system(size: 11))
                                .frame(height: chartH / CGFloat(maxY), alignment: .top)
                        }
                    }
                    .frame(width: leftPad - 6, height: chartH, alignment: .topTrailing)
                    
                    // bars
                    HStack(alignment: .bottom, spacing: (chartW - 12 * 14) / 11) {
                        ForEach(0..<12, id: \.self) { i in
                            let v = min(values[i], maxY)
                            RoundedRectangle(cornerRadius: 6)
                                .fill(i == 6
                                      ? Color(red: 0.96, green: 0.42, blue: 0.24)
                                      : Color(red: 0.67, green: 0.84, blue: 0.95))
                                .frame(width: 14, height: CGFloat(v) / CGFloat(maxY) * chartH)
                        }
                    }
                    .offset(x: leftPad + (chartW / 12 - 14) / 2, y: 0)
                }
                .frame(height: chartH)
                
                HStack(spacing: 0) {
                    Spacer().frame(width: leftPad)
                    ForEach(0..<12, id: \.self) { i in
                        Text(months[i])
                            .font(.system(size: 11))
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }
}

private struct DonutSegment: View {
    let start: Double
    let end: Double
    let color: Color
    
    var body: some View {
        Circle()
            .trim(from: start, to: end)
            .stroke(color, style: StrokeStyle(lineWidth: 24, lineCap: .butt))
            .rotationEffect(.degrees(-90))
    }
}
