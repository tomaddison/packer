import SwiftUI
import SwiftData

struct PackCard: View {
    let pack: Pack

    private var packItems: [Item] { pack.items.filter { !$0.inWishlist } }
    private var totalCount: Int { packItems.count }
    private var packedCount: Int { packItems.filter(\.isChecked).count }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(pack.imageAssetName)
                .resizable()
                .scaledToFit()
                .frame(height: 110)
                .frame(maxWidth: .infinity)
                .padding(8)

            VStack(alignment: .leading, spacing: 4) {
                Text(pack.name)
                    .font(.packerHeadline)
                    .foregroundStyle(Color.packerText)
                    .lineLimit(1)
                    .truncationMode(.tail)

                Text("\(packedCount) / \(totalCount) packed")
                    .font(.packerCaption)
                    .foregroundStyle(Color.packerText.opacity(0.7))
            }
            .padding(.horizontal, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(pack.name), \(packedCount) of \(totalCount) packed")
        .accessibilityAddTraits(.isButton)
    }
}

private struct PackCardPreviewHarness: View {
    @Query(sort: \Pack.sortOrder) private var packs: [Pack]

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        ZStack {
            Color.packerBackground.ignoresSafeArea()
            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(packs) { pack in
                        PackCard(pack: pack)
                    }
                }
                .padding(Constants.Layout.standardPadding)
            }
        }
    }
}

#Preview("Grid") {
    PackCardPreviewHarness()
        .modelContainer(SampleData.previewContainer())
}
