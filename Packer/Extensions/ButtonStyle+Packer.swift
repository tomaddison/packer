import SwiftUI

struct PressScaleButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(scale(for: configuration))
            .opacity(opacity(for: configuration))
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }

    private func scale(for configuration: Configuration) -> CGFloat {
        guard !reduceMotion else { return 1.0 }
        return configuration.isPressed ? 0.96 : 1.0
    }

    private func opacity(for configuration: Configuration) -> Double {
        guard reduceMotion else { return 1.0 }
        return configuration.isPressed ? 0.9 : 1.0
    }
}

extension ButtonStyle where Self == PressScaleButtonStyle {
    static var packerPress: PressScaleButtonStyle { PressScaleButtonStyle() }
}
