import SwiftUI

struct PackerFAB: View {
    let action: () -> Void
    var accessibilityLabel: String

    var body: some View {
        Button(action: action) {
            Image(systemName: "square.and.pencil")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Color.packerBackground)
                .frame(width: 56, height: 56)
                .background(Circle().fill(Color.packerPrimary))
                .shadow(color: Color.packerText.opacity(0.18), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.packerPress)
        .dynamicTypeSize(.large)
        .accessibilityLabel(accessibilityLabel)
    }
}

#Preview {
    ZStack(alignment: .bottomTrailing) {
        Color.packerBackground.ignoresSafeArea()
        PackerFAB(action: {}, accessibilityLabel: "Add item")
            .padding(Constants.Layout.standardPadding)
    }
}
