import SwiftUI
import SwiftData

struct JTBD_Amazon_LadderApp: View {
    var body: some View {
        TabBarView()
            .preferredColorScheme(.light)
            .modelContainer(for: [
                TaskModel.self,
            ])
    }
}
