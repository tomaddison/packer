import SwiftUI
import SwiftData
import UIKit

struct WishlistItemSheet: View {
    enum Mode { case new, edit }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let item: Item
    let mode: Mode

    @State private var name: String
    @State private var url: String
    @State private var showingDeleteConfirmation = false
    @State private var didDelete = false
    @FocusState private var nameFocused: Bool

    init(item: Item, mode: Mode) {
        self.item = item
        self.mode = mode
        _name = State(initialValue: item.name)
        _url = State(initialValue: item.url ?? "")
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedURL: String {
        url.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canSave: Bool { Item.isValid(name: trimmedName) }

    private var resolvedURL: URL? {
        guard !trimmedURL.isEmpty else { return nil }
        return Item.normalizedURL(from: trimmedURL)
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    titleField
                    linkSection
                    actionButtons
                }
                .padding(.horizontal, Constants.Layout.standardPadding)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.packerBackground)
        .presentationBackground(Color.packerBackground)
        .presentationDetents([.medium, .large])
        .onAppear {
            if mode == .new { nameFocused = true }
        }
        .onDisappear(perform: commitOnDismiss)
        .alert("Delete this item?", isPresented: $showingDeleteConfirmation) {
            Button("Delete item", role: .destructive, action: deleteItem)
            Button("Keep it", role: .cancel) {}
        } message: {
            Text("It goes off the wishlist for good.")
        }
    }

    // MARK: - Top bar

    private var topBar: some View {
        Text(mode == .new ? "New Wishlist Item" : "Edit Wishlist Item")
            .font(.packerHeadline)
            .foregroundStyle(Color.packerText)
            .lineLimit(1)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Constants.Layout.standardPadding)
            .padding(.top, 32)
            .padding(.bottom, 12)
    }

    // MARK: - Sections

    private var titleField: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("Title")
            TextField("Item name", text: $name)
                .font(.packerBody)
                .foregroundStyle(Color.packerText)
                .focused($nameFocused)
                .submitLabel(.done)
                .textInputAutocapitalization(.sentences)
                .onChange(of: name) { _, new in
                    let limit = Constants.Validation.itemNameMaxLength
                    if new.count > limit {
                        name = String(new.prefix(limit))
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(outlinedFieldBackground)
        }
    }

    private var linkSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("Link")
            TextField("https://", text: $url)
                .font(.packerBody)
                .foregroundStyle(Color.packerText)
                .textContentType(.URL)
                .keyboardType(.URL)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.done)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(outlinedFieldBackground)
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            if let resolved = resolvedURL {
                HStack(spacing: 12) {
                    ShareLink(item: resolved) {
                        centeredSandLabel("Share Link", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(.packerPress)

                    Button {
                        UIApplication.shared.open(resolved)
                    } label: {
                        centeredSandLabel("Open Link", systemImage: "safari")
                    }
                    .buttonStyle(.packerPress)
                }
            }
            if mode == .edit {
                SandActionButton("Delete Item", systemImage: "trash", tint: Color.packerDestructive) {
                    showingDeleteConfirmation = true
                }
            }
        }
    }

    private func centeredSandLabel(_ title: String, systemImage: String, tint: Color = .packerText) -> some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .semibold))
            Text(title)
                .font(.packerBody)
        }
        .foregroundStyle(tint)
        .padding(.vertical, 14)
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.packerSand)
        )
    }

    private var outlinedFieldBackground: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(Color.packerBackground)
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.packerSand, lineWidth: 1.5)
            )
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.packerSmall)
            .foregroundStyle(Color.packerText.opacity(0.55))
    }

    // MARK: - Actions

    private func commitOnDismiss() {
        if didDelete { return }
        // Empty name in .new mode: drop the placeholder the parent inserted.
        if mode == .new && !canSave {
            let pack = item.pack
            modelContext.delete(item)
            pack?.updatedAt = .now
            return
        }
        guard canSave else { return }
        let oldURL = item.url ?? ""
        item.name = trimmedName
        item.url = trimmedURL.isEmpty ? nil : trimmedURL
        item.pack?.updatedAt = .now
        if trimmedURL != oldURL {
            item.linkTitle = nil
            item.linkImageData = nil
            if !trimmedURL.isEmpty { fetchMetadata() }
        }
    }

    private func deleteItem() {
        let pack = item.pack
        didDelete = true
        modelContext.delete(item)
        pack?.updatedAt = .now
        dismiss()
    }

    private func fetchMetadata() {
        guard let resolved = resolvedURL else { return }
        let itemID = item.id
        let pack = item.pack
        Task { @MainActor in
            let (title, imageData) = await LinkMetadataService.fetch(url: resolved)
            guard title != nil || imageData != nil else { return }
            if let match = pack?.items.first(where: { $0.id == itemID }) {
                if let title { match.linkTitle = title }
                if let imageData { match.linkImageData = imageData }
                pack?.updatedAt = .now
            }
        }
    }
}


private struct WishlistItemSheetPreviewHarness: View {
    @Query(sort: \Pack.sortOrder) private var packs: [Pack]

    var body: some View {
        if let item = packs.first?.items.first(where: { $0.inWishlist }) {
            WishlistItemSheet(item: item, mode: .edit)
        } else {
            Text("No sample wishlist item")
        }
    }
}

#Preview {
    WishlistItemSheetPreviewHarness()
        .modelContainer(SampleData.previewContainer())
}
