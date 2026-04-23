import SwiftUI
import SwiftData
import UIKit

struct WishlistView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let pack: Pack

    @State private var sheetTarget: SheetTarget?
    @State private var pendingDeletion: Item?

    private var wishlistItems: [Item] {
        pack.items.filter { $0.inWishlist }.sorted { $0.sortOrder < $1.sortOrder }
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            content
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.packerBackground.ignoresSafeArea())
        .overlay(alignment: .bottomTrailing) {
            PackerFAB(action: addItem, accessibilityLabel: "New wishlist item")
                .padding(Constants.Layout.standardPadding)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $sheetTarget) { target in
            WishlistItemSheet(item: target.item, mode: target.mode)
        }
        .alert("Delete this item?", isPresented: deleteAlertBinding, presenting: pendingDeletion) { item in
            Button("Delete item", role: .destructive) {
                delete(item)
            }
            Button("Keep it", role: .cancel) {}
        } message: { _ in
            Text("It goes off the wishlist for good.")
        }
        .task {
            backfillMissingMetadata()
        }
    }

    private var topBar: some View {
        ZStack {
            Text("Wishlist")
                .font(.packerHeadline)
                .foregroundStyle(Color.packerText)

            HStack {
                Button {
                    dismiss()
                } label: {
                    ToolbarSquircle(systemImage: "chevron.left")
                }
                .buttonStyle(.packerPress)
                .accessibilityLabel("Back")
                Spacer()
            }
        }
        .padding(.horizontal, Constants.Layout.standardPadding)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    @ViewBuilder
    private var content: some View {
        if wishlistItems.isEmpty {
            emptyState
        } else {
            list
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "star")
                .font(.system(size: 40, weight: .regular))
                .foregroundStyle(Color.packerPrimary.opacity(0.6))
            Text("Nothing on the wishlist yet.")
                .font(.packerBody)
                .foregroundStyle(Color.packerText.opacity(0.7))
            Text("Tap the pencil to start a list of things to add.")
                .font(.packerCaption)
                .foregroundStyle(Color.packerText.opacity(0.5))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, Constants.Layout.standardPadding)
        .accessibilityElement(children: .combine)
    }

    private var list: some View {
        List {
            ForEach(wishlistItems) { item in
                SavedWishlistRow(item: item) {
                    sheetTarget = SheetTarget(item: item, mode: .edit)
                }
                .listRowBackground(Color.packerBackground)
                .listRowSeparator(.hidden)
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    Button {
                        pendingDeletion = item
                    } label: {
                        Label("Delete", systemImage: "trash")
                            .foregroundStyle(.white)
                    }
                    .tint(.red)
                    Button {
                        promoteToPack(item)
                    } label: {
                        Label("Pack", systemImage: "tray.and.arrow.down")
                            .foregroundStyle(.white)
                    }
                    .tint(Color.packerPrimary)
                }
            }
            // Trailing spacer so the FAB never sits on top of the last row.
            Section {
                Color.clear
                    .frame(height: 80)
                    .listRowBackground(Color.packerBackground)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets())
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.packerBackground)
    }

    private var deleteAlertBinding: Binding<Bool> {
        Binding(
            get: { pendingDeletion != nil },
            set: { if !$0 { pendingDeletion = nil } }
        )
    }

    // MARK: - Actions

    private func addItem() {
        HapticManager.selection()
        let nextSort = (wishlistItems.map(\.sortOrder).min() ?? 0) - 1
        let item = Item(
            name: "",
            isChecked: false,
            inWishlist: true,
            sortOrder: nextSort,
            pack: pack
        )
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            modelContext.insert(item)
            pack.updatedAt = .now
        }
        sheetTarget = SheetTarget(item: item, mode: .new)
    }

    private func promoteToPack(_ item: Item) {
        HapticManager.selection()
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            let packItems = pack.items.filter { !$0.inWishlist }
            let nextSortOrder = (packItems.map(\.sortOrder).min() ?? 0) - 1
            item.inWishlist = false
            item.sortOrder = nextSortOrder
            pack.updatedAt = .now
        }
    }

    private func delete(_ item: Item) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
            modelContext.delete(item)
            pack.updatedAt = .now
        }
    }

    private func backfillMissingMetadata() {
        for item in wishlistItems where item.linkTitle == nil && item.linkImageData == nil {
            guard let raw = item.url,
                  let url = Item.normalizedURL(from: raw.trimmingCharacters(in: .whitespacesAndNewlines))
            else { continue }
            let itemID = item.id
            Task { @MainActor in
                let (title, imageData) = await LinkMetadataService.fetch(url: url)
                guard title != nil || imageData != nil else { return }
                if let match = pack.items.first(where: { $0.id == itemID }) {
                    if let title { match.linkTitle = title }
                    if let imageData { match.linkImageData = imageData }
                    pack.updatedAt = .now
                }
            }
        }
    }
}

// .sheet(item:) wrapper so we can pass the mode alongside the item.
private struct SheetTarget: Identifiable {
    let item: Item
    let mode: WishlistItemSheet.Mode
    var id: UUID { item.id }
}

// Saved wishlist row: read-only preview that opens the edit sheet on tap.
private struct SavedWishlistRow: View {
    let item: Item
    let onTap: () -> Void

    private var hasURL: Bool {
        guard let url = item.url else { return false }
        return !url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                preview
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .font(.packerBody)
                        .foregroundStyle(Color.packerText)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    secondaryLine
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint("Double tap to edit")
        .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder
    private var preview: some View {
        if let data = item.linkImageData, let uiImage = UIImage(data: data) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: 52, height: 52)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        } else {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.packerPrimary.opacity(0.1))
                .frame(width: 52, height: 52)
                .overlay(
                    Image(systemName: hasURL ? "link" : "star")
                        .font(.title3)
                        .foregroundStyle(Color.packerPrimary)
                )
        }
    }

    @ViewBuilder
    private var secondaryLine: some View {
        if let title = item.linkTitle, !title.isEmpty {
            Text(title)
                .font(.packerSmall)
                .foregroundStyle(Color.packerText.opacity(0.65))
                .lineLimit(1)
        } else if hasURL, let url = item.url {
            HStack(spacing: 4) {
                Image(systemName: "link")
                    .font(.system(size: 10, weight: .semibold))
                Text(displayHost(url))
                    .font(.packerSmall)
                    .lineLimit(1)
            }
            .foregroundStyle(Color.packerText.opacity(0.65))
        }
    }

    private var accessibilityLabel: String {
        if hasURL, let url = item.url {
            return "\(item.name), with link to \(displayHost(url))"
        }
        return item.name
    }

    private func displayHost(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if let url = Item.normalizedURL(from: trimmed), let host = url.host {
            return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
        }
        return trimmed
    }
}

private struct WishlistPreviewHarness: View {
    @Query(sort: \Pack.sortOrder) private var packs: [Pack]

    var body: some View {
        NavigationStack {
            if let first = packs.first {
                WishlistView(pack: first)
            } else {
                Text("No sample pack")
            }
        }
    }
}

#Preview {
    WishlistPreviewHarness()
        .modelContainer(SampleData.previewContainer())
}
