import SwiftUI
import SwiftData

struct PackListView: View {
    @Query(sort: \Pack.sortOrder, order: .forward) private var packs: [Pack]

    @State private var path = NavigationPath()

    // Wordmark height plus the fade strip below it.
    private let headerHeight: CGFloat = 56
    private let fadeHeight: CGFloat = 24

    var body: some View {
        NavigationStack(path: $path) {
            ZStack(alignment: .bottom) {
                Color.packerBackground.ignoresSafeArea()

                if packs.isEmpty {
                    VStack(spacing: 0) {
                        header
                        emptyState
                    }
                } else {
                    ZStack(alignment: .top) {
                        grid
                        headerOverlay
                    }
                }

                addButton
                    .padding(.bottom, Constants.Layout.standardPadding)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: NewPackFlow.self) { _ in
                NewPackSetupView()
            }
            .navigationDestination(for: Pack.self) { pack in
                PackDetailView(pack: pack)
            }
        }
    }

    // MARK: - Subviews

    private var header: some View {
        Text("PACKER")
            .font(.packerLogo)
            .foregroundStyle(Color.packerPrimary)
            .frame(maxWidth: .infinity)
            .padding(.top, 8)
            .padding(.bottom, 16)
            .accessibilityAddTraits(.isHeader)
    }

    private var headerOverlay: some View {
        VStack(spacing: 0) {
            header
                .background(Color.packerBackground)
            LinearGradient(
                colors: [Color.packerBackground, Color.packerBackground.opacity(0)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: fadeHeight)
        }
        .allowsHitTesting(false)
    }

    private var grid: some View {
        PackReorderGrid(
            packs: Array(packs),
            topInset: headerHeight + fadeHeight,
            onSelect: { pack in path.append(pack) },
            onReorder: { reordered in
                for (index, pack) in reordered.enumerated() {
                    pack.sortOrder = index
                }
            }
        )
    }

    private var emptyState: some View {
        EmptyStateView(
            headline: "Ready to get packing?",
            ctaTitle: "Build a pack",
            ctaAction: startNewPack
        )
    }

    private var addButton: some View {
        Button(action: startNewPack) {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.system(size: 18, weight: .semibold))
                Text("Add")
                    .font(.packerBody)
            }
            .foregroundStyle(Color.packerBackground)
            .padding(.horizontal, 32)
            .padding(.vertical, 14)
            .background(Capsule().fill(Color.packerPrimary))
            .shadow(color: Color.packerText.opacity(0.18), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.packerPress)
        .dynamicTypeSize(.large)
        .accessibilityLabel("New Pack")
    }

    // MARK: - Actions

    private func startNewPack() {
        HapticManager.selection()
        path.append(NewPackFlow())
    }
}

// Marker pushed onto the nav stack to enter the new-pack flow.
struct NewPackFlow: Hashable {
    let id = UUID()
}

#Preview("Seeded") {
    PackListView()
        .modelContainer(SampleData.previewContainer())
}

#Preview("Empty") {
    PackListView()
        .modelContainer(for: [Pack.self, Item.self], inMemory: true)
}
