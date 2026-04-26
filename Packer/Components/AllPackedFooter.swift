import SwiftUI

struct AllPackedFooter: View {
    var body: some View {
        VStack(spacing: 8) {
            YakIllustration(height: 32)

            Text("All loaded. Ready to roll.")
                .font(.custom("Aspekta-700", size: 14, relativeTo: .subheadline))
                .foregroundStyle(Color.packerText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("All items packed")
    }
}

#Preview {
    AllPackedFooter()
        .background(Color.packerBackground)
}
