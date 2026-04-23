import SwiftUI

struct BagImageCarousel: View {
    @Binding var selection: String

    var body: some View {
        GeometryReader { proxy in
            let itemSize: CGFloat = 140
            let sideInset = max((proxy.size.width - itemSize) / 2, 0)

            ScrollView(.horizontal) {
                LazyHStack(spacing: 20) {
                    ForEach(BagImage.all, id: \.self) { asset in
                        Image(asset)
                            .resizable()
                            .scaledToFit()
                            .frame(width: itemSize, height: itemSize)
                            .scrollTransition(.interactive, axis: .horizontal) { content, phase in
                                content
                                    .scaleEffect(phase.isIdentity ? 1.0 : 0.65)
                                    .opacity(phase.isIdentity ? 1.0 : 0.35)
                            }
                            .accessibilityLabel(accessibleName(for: asset))
                            .id(asset)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollIndicators(.hidden)
            .contentMargins(.horizontal, sideInset, for: .scrollContent)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: scrollPositionBinding)
        }
        .frame(height: 180)
    }

    private var scrollPositionBinding: Binding<String?> {
        Binding(
            get: { selection },
            set: { newValue in
                if let newValue { selection = newValue }
            }
        )
    }

    private func accessibleName(for asset: String) -> String {
        asset
            .replacingOccurrences(of: "packer_", with: "")
            .replacingOccurrences(of: "_", with: " ")
            .capitalized
    }
}

private struct BagImageCarouselPreviewHarness: View {
    @State private var selection = BagImage.default

    var body: some View {
        ZStack {
            Color.packerBackground.ignoresSafeArea()
            BagImageCarousel(selection: $selection)
        }
    }
}

#Preview {
    BagImageCarouselPreviewHarness()
}
