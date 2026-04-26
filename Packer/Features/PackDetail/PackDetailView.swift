import SwiftUI
import SwiftData
import UIKit

struct PackDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let pack: Pack

    @State private var showingEditPack = false
    @State private var showingDeleteConfirmation = false
    @State private var showingResetConfirmation = false
    @State private var newlyCreatedItemID: UUID?
    @State private var focusedItemID: UUID?
    @FocusState private var isEditingTitle: Bool
    @State private var draftTitle: String = ""
    @State private var keyboardHeight: CGFloat = 0
    @State private var keyboardAnimationDuration: Double = 0.25

    private var packItems: [Item] {
        pack.items.filter { !$0.inWishlist }.sorted { $0.sortOrder < $1.sortOrder }
    }

    private var totalCount: Int { packItems.count }
    private var packedCount: Int { packItems.lazy.filter(\.isChecked).count }

    private var shouldShowYak: Bool {
        let committed = packItems.filter {
            !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        guard !committed.isEmpty else { return false }
        return committed.allSatisfy(\.isChecked)
    }

    private var isAnyFieldFocused: Bool {
        isEditingTitle || focusedItemID != nil
    }

    var body: some View {
        content
            .safeAreaInset(edge: .top, spacing: 0) {
                VStack(spacing: 0) {
                    topBar
                    header
                }
                .background(Color.packerBackground)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.packerBackground.ignoresSafeArea())
            .overlay(alignment: .bottomTrailing) {
                PackerFAB(action: addItem, accessibilityLabel: "New item")
                    .padding(Constants.Layout.standardPadding)
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { note in
                guard let frame = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
                let duration = note.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double ?? 0.25
                keyboardAnimationDuration = duration > 0 ? duration : 0.25
                let newHeight = max(0, UIScreen.main.bounds.maxY - frame.minY)
                withAnimation(reduceMotion ? nil : .smooth(duration: keyboardAnimationDuration)) {
                    keyboardHeight = newHeight
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                withAnimation(reduceMotion ? nil : .smooth(duration: keyboardAnimationDuration)) {
                    keyboardHeight = 0
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .task {
                LinkMetadataService.prefetchWishlistMetadata(for: pack)
            }
            .sheet(isPresented: $showingEditPack) {
                EditPackView(pack: pack)
            }
            .alert("Delete this pack?", isPresented: $showingDeleteConfirmation) {
                Button("Delete pack", role: .destructive, action: deletePack)
                Button("Keep it", role: .cancel) {}
            } message: {
                Text("Items go with it. Cannot be undone.")
            }
            .alert("Reset this pack?", isPresented: $showingResetConfirmation) {
                Button("Reset", action: resetPack)
                Button("Keep packed", role: .cancel) {}
            } message: {
                Text("Everything goes back to unpacked. Ready for the next trip.")
            }
    }

    // MARK: - Subviews

    private var topBar: some View {
        HStack(spacing: 8) {
            Button {
                dismiss()
            } label: {
                ToolbarSquircle(systemImage: "chevron.left")
            }
            .buttonStyle(.packerPress)
            .accessibilityLabel("Back")

            NavigationLink {
                WishlistView(pack: pack)
            } label: {
                ToolbarSquircle(systemImage: "star")
            }
            .buttonStyle(.packerPress)
            .accessibilityLabel("Wishlist")

            Spacer()

            Menu {
                Button {
                    showingEditPack = true
                } label: {
                    Label("Edit Pack", systemImage: "pencil")
                }
                .tint(Color.packerText)
                Button {
                    showingResetConfirmation = true
                } label: {
                    Label("Reset Pack", systemImage: "arrow.counterclockwise")
                }
                .tint(Color.packerText)
                .disabled(packedCount == 0)
                Button(role: .destructive) {
                    showingDeleteConfirmation = true
                } label: {
                    Label("Delete Pack", systemImage: "trash")
                }
                .tint(Color.packerDestructive)
            } label: {
                ToolbarSquircle(systemImage: "ellipsis")
            }
            .menuStyle(.button)
            .buttonStyle(.packerPress)
            .accessibilityLabel("Pack actions")
        }
        .padding(.horizontal, Constants.Layout.standardPadding)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .leading) {
                Text(pack.name)
                    .font(.packerTitle)
                    .foregroundStyle(Color.packerText)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .opacity(isEditingTitle ? 0 : 1)
                    .allowsHitTesting(false)

                TextField("", text: $draftTitle, axis: .vertical)
                    .font(.packerTitle)
                    .foregroundStyle(Color.packerText)
                    .lineLimit(1...2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textInputAutocapitalization(.words)
                    .submitLabel(.done)
                    .focused($isEditingTitle)
                    .opacity(isEditingTitle ? 1 : 0)
                    .allowsHitTesting(isEditingTitle)
                    .onSubmit { commitTitle() }
                    .onChange(of: draftTitle) { _, newValue in
                        if newValue.contains("\n") {
                            draftTitle = newValue.replacingOccurrences(of: "\n", with: "")
                            commitTitle()
                        } else if newValue.count > Constants.Validation.packNameMaxLength {
                            draftTitle = String(newValue.prefix(Constants.Validation.packNameMaxLength))
                        }
                    }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .onTapGesture {
                handleTitleTap()
            }

            if totalCount > 0 {
                Text("\(packedCount) / \(totalCount) packed")
                    .font(.packerBody)
                    .foregroundStyle(Color.packerText.opacity(0.7))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Constants.Layout.standardPadding)
        .padding(.top, 8)
        .padding(.bottom, 16)
        .onChange(of: isEditingTitle) { _, focused in
            if !focused { commitTitle() }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(totalCount > 0
            ? "\(pack.name), \(packedCount) of \(totalCount) packed"
            : pack.name)
        .accessibilityAddTraits(.isHeader)
    }

    private func handleTitleTap() {
        guard !isEditingTitle else { return }
        focusedItemID = nil
        draftTitle = pack.name
        isEditingTitle = true
    }

    private func commitTitle() {
        let trimmed = draftTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if Pack.isValid(name: trimmed) {
            pack.name = trimmed
            pack.updatedAt = .now
        }
        isEditingTitle = false
    }

    @ViewBuilder
    private var content: some View {
        if packItems.isEmpty {
            emptyState
        } else {
            itemList
        }
    }

    private var emptyState: some View {
        EmptyStateView(headline: "Let's get packing.")
    }

    private var itemList: some View {
        ScrollViewReader { proxy in
            List {
                Section {
                    if shouldShowYak {
                        AllPackedFooter()
                            .id("all-packed-yak")
                            .listRowBackground(Color.packerBackground)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets())
                    }
                    ForEach(packItems) { item in
                        ItemRow(
                            item: item,
                            onToggle: { toggle(item) },
                            focusedItemID: $focusedItemID,
                            autoFocusOnAppear: item.id == newlyCreatedItemID,
                            onEmptyDismiss: { handleEmpty(item) },
                            onSubmitNext: { insertItem(below: item) },
                            onBackspaceOnEmpty: { handleBackspace(on: item) }
                        )
                        .id(item.id)
                        .listRowBackground(Color.packerBackground)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16))
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                delete(item)
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundStyle(.white)
                            }
                            .tint(.red)
                            .accessibilityLabel("Delete")
                            Button {
                                moveToWishlist(item)
                            } label: {
                                Label("Wishlist", systemImage: "star")
                                    .foregroundStyle(.white)
                            }
                            .tint(Color.packerSecondary)
                        }
                    }
                    .onMove(perform: movePackItems)
                }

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
            .animation(reduceMotion ? nil : .smooth(duration: 0.32), value: shouldShowYak)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear
                    .frame(height: keyboardHeight > 0 ? keyboardHeight + 24 : 0)
                    .allowsHitTesting(false)
            }
            .onChange(of: focusedItemID) { _, newID in
                guard let newID, newID != newlyCreatedItemID else { return }
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                    proxy.scrollTo(newID, anchor: .center)
                }
            }
        }
    }

    // MARK: - Actions

    private func addItem() {
        HapticManager.selection()
        let nextSort = (packItems.map(\.sortOrder).min() ?? 0) - 1
        withAnimation(reduceMotion ? nil : .smooth(duration: 0.32)) {
            let item = Item(
                name: "",
                isChecked: false,
                sortOrder: nextSort,
                pack: pack
            )
            modelContext.insert(item)
            pack.updatedAt = .now
            newlyCreatedItemID = item.id
        }
    }

    private func insertItem(below current: Item) {
        HapticManager.selection()
        let targetSort = current.sortOrder + 1
        withAnimation(reduceMotion ? nil : .smooth(duration: 0.32)) {
            for sibling in packItems where sibling.sortOrder >= targetSort {
                sibling.sortOrder += 1
            }
            let item = Item(
                name: "",
                isChecked: false,
                sortOrder: targetSort,
                pack: pack
            )
            modelContext.insert(item)
            pack.updatedAt = .now
            newlyCreatedItemID = item.id
        }
    }

    private func handleEmpty(_ item: Item) {
        if newlyCreatedItemID == item.id { newlyCreatedItemID = nil }
        if focusedItemID == item.id { focusedItemID = nil }
        if item.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
                modelContext.delete(item)
                pack.updatedAt = .now
            }
        }
    }

    private func handleBackspace(on item: Item) {
        let items = packItems
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        guard idx > 0 else {
            handleEmpty(item)
            return
        }
        let previous = items[idx - 1]
        if newlyCreatedItemID == item.id { newlyCreatedItemID = nil }
        // Sync handoff so the keyboard keeps a live responder during the swap.
        focusedItemID = previous.id
        BackspaceTextField.requestFocus(id: previous.id)
        DispatchQueue.main.async {
            modelContext.delete(item)
            pack.updatedAt = .now
        }
    }

    private func dismissKeyboard() {
        focusedItemID = nil
        isEditingTitle = false
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil
        )
    }

    private func toggle(_ item: Item) {
        if isAnyFieldFocused {
            dismissKeyboard()
            return
        }
        HapticManager.selection()
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
            item.isChecked.toggle()
            pack.updatedAt = .now
        }
    }

    private func resetPack() {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            for item in pack.items where item.isChecked && !item.inWishlist {
                item.isChecked = false
            }
            pack.updatedAt = .now
        }
        HapticManager.notification(.success)
    }

    private func delete(_ item: Item) {
        if focusedItemID == item.id { focusedItemID = nil }
        if newlyCreatedItemID == item.id { newlyCreatedItemID = nil }
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
            modelContext.delete(item)
            pack.updatedAt = .now
        }
    }

    private func moveToWishlist(_ item: Item) {
        HapticManager.selection()
        if focusedItemID == item.id { focusedItemID = nil }
        if newlyCreatedItemID == item.id { newlyCreatedItemID = nil }
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            let wishlistItems = pack.items.filter { $0.inWishlist }
            let nextSortOrder = (wishlistItems.map(\.sortOrder).min() ?? 0) - 1
            item.inWishlist = true
            item.isChecked = false
            item.sortOrder = nextSortOrder
            pack.updatedAt = .now
        }
    }

    private func movePackItems(from source: IndexSet, to destination: Int) {
        HapticManager.selection()
        var reordered = packItems
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, item) in reordered.enumerated() {
            item.sortOrder = index
        }
        pack.updatedAt = .now
    }

    private func deletePack() {
        dismiss()
        DispatchQueue.main.async {
            modelContext.delete(pack)
        }
    }
}

private struct PackDetailPreviewHarness: View {
    @Query(sort: \Pack.sortOrder) private var packs: [Pack]

    var body: some View {
        NavigationStack {
            if let first = packs.first {
                PackDetailView(pack: first)
            } else {
                Text("No sample pack")
            }
        }
    }
}

@MainActor
private func emptyPackContainer() -> ModelContainer {
    let schema = Schema([Pack.self, Item.self])
    let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: schema, configurations: [config])
    let pack = Pack(name: "New Trip", sortOrder: 0)
    container.mainContext.insert(pack)
    return container
}

#Preview("Seeded") {
    PackDetailPreviewHarness()
        .modelContainer(SampleData.previewContainer())
}

#Preview("Empty") {
    PackDetailPreviewHarness()
        .modelContainer(emptyPackContainer())
}
