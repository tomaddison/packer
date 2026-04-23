import SwiftUI

struct YakIllustration: View {
    var height: CGFloat = 60
    var tint: Color = .packerPrimary

    var body: some View {
        Image("Yak")
            .resizable()
            .scaledToFit()
            .frame(height: height)
            .foregroundStyle(tint)
            .accessibilityHidden(true)
    }
}

#Preview("Default") {
    YakIllustration()
        .padding()
        .background(Color.packerBackground)
}

#Preview("Large") {
    YakIllustration(height: 120)
        .padding()
        .background(Color.packerBackground)
}

#Preview("Inverted") {
    YakIllustration(tint: .packerBackground)
        .padding(40)
        .background(Color.packerPrimary)
}
