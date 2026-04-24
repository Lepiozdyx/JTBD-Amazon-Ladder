import SwiftUI
import SwiftData

@main
struct JTBD_Amazon_LadderApp: App {
    var body: some Scene {
        WindowGroup {
            TabBarView()
                .preferredColorScheme(.light)
        }
        .modelContainer(for: [
            TaskModel.self,
        ])
    }
}
