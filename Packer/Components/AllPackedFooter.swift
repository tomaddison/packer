import SwiftUI

struct AllPackedFooter: View {
    var body: some View {
        VStack(spacing: 12) {
            YakIllustration()

            Text("All loaded. Ready to roll.")
                .font(.packerCaption)
                .foregroundStyle(Color.packerText.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("All items packed")
    }
}

#Preview {
    AllPackedFooter()
        .background(Color.packerBackground)
}
