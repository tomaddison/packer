import SwiftUI
import SwiftData

struct RootView: View {
    var body: some View {
        PackListView()
            .preferredColorScheme(.light)
            .tint(Color.packerText)
    }
}

#Preview {
    RootView()
        .modelContainer(SampleData.previewContainer())
}
