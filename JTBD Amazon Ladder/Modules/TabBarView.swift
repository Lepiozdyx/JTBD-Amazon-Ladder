import SwiftUI

// MARK: - Tabs

enum AppTab: CaseIterable {
    case dashboard, archive, statistics

    var title: String {
        switch self {
        case .dashboard:  return "Dashboard"
        case .archive:    return "Archive"
        case .statistics: return "Statistics"
        }
    }

    var icon: String {
        switch self {
        case .dashboard:  return "list.bullet"
        case .archive:    return "folder"
        case .statistics: return "chart.bar.fill"
        }
    }
}

// MARK: - Tab Bar

struct TabBarView: View {
    @State private var selected: AppTab = .dashboard

    private let activeOrange  = Color(red: 1.0, green: 0.65, blue: 0.1)
    private let activeBg      = Color(red: 1.0, green: 0.65, blue: 0.1)
    private let inactiveBg    = Color(red: 0.18, green: 0.22, blue: 0.42)
    private let barStart      = Color(red: 0.18, green: 0.48, blue: 0.92)
    private let barEnd        = Color(red: 0.10, green: 0.32, blue: 0.78)

    var body: some View {
        ZStack(alignment: .bottom) {
            // Content
            Group {
                switch selected {
                case .dashboard:  DashboardView()
                case .archive:    ArchiveView()
                case .statistics: StatisticsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()

            HStack(spacing: 0) {
                ForEach(AppTab.allCases, id: \.title) { tab in
                    tabButton(tab)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(
                LinearGradient(
                    colors: [barStart, barEnd],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .clipShape(RoundedRectangle(cornerRadius: 32))
            )
        }
    }

    @ViewBuilder
    private func tabButton(_ tab: AppTab) -> some View {
        let isActive = selected == tab

        Button {
            selected = tab
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    Circle()
                        .fill(isActive ? activeBg : inactiveBg)
                        .frame(width: 52, height: 52)

                    Image(systemName: tab.icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(isActive ? .white : .white.opacity(0.9))
                }

                Text(tab.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(isActive ? activeOrange : .white)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}
