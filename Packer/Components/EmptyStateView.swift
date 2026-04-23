import SwiftUI

struct EmptyStateView: View {
    let headline: String
    var ctaTitle: String? = nil
    var ctaAction: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 20) {
            YakIllustration()

            Text(headline)
                .font(.packerHeadline)
                .foregroundStyle(Color.packerText)
                .multilineTextAlignment(.center)

            if let ctaTitle, let ctaAction {
                Button(action: ctaAction) {
                    Text(ctaTitle)
                        .font(.packerBody)
                        .foregroundStyle(Color.packerBackground)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(RoundedRectangle.packer().fill(Color.packerPrimary))
                }
                .buttonStyle(.packerPress)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(Constants.Layout.standardPadding)
        .accessibilityElement(children: .contain)
    }
}

#Preview("With CTA") {
    ZStack {
        Color.packerBackground.ignoresSafeArea()
        EmptyStateView(
            headline: "Ready to get packing?",
            ctaTitle: "Build a pack",
            ctaAction: {}
        )
    }
}

#Preview("Without CTA") {
    ZStack {
        Color.packerBackground.ignoresSafeArea()
        EmptyStateView(headline: "Let's get packing.")
    }
}
