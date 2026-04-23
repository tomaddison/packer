import SwiftUI
import SwiftData

struct EditPackView: View {
    @Environment(\.dismiss) private var dismiss
    let pack: Pack

    @State private var selectedImage: String
    @State private var name: String

    init(pack: Pack) {
        self.pack = pack
        _selectedImage = State(initialValue: pack.imageAssetName)
        _name = State(initialValue: pack.name)
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var isValid: Bool { Pack.isValid(name: name) }

    var body: some View {
        VStack(spacing: 24) {
            topBar
            BagImageCarousel(selection: $selectedImage)
            titleField
                .padding(.horizontal, Constants.Layout.standardPadding)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.packerBackground.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            saveButton
                .padding(.horizontal, Constants.Layout.standardPadding)
                .padding(.bottom, 12)
        }
        .presentationBackground(Color.packerBackground)
    }

    private var topBar: some View {
        Text("Edit Pack")
            .font(.packerHeadline)
            .foregroundStyle(Color.packerText)
            .lineLimit(1)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Constants.Layout.standardPadding)
            .padding(.top, 32)
            .padding(.bottom, 4)
    }

    private var titleField: some View {
        TextField("Name", text: $name)
            .font(.packerTitle)
            .foregroundStyle(Color.packerText)
            .textInputAutocapitalization(.words)
            .autocorrectionDisabled(false)
            .submitLabel(.done)
            .frame(maxWidth: .infinity, alignment: .leading)
            .onChange(of: name) { _, newValue in
                let limit = Constants.Validation.packNameMaxLength
                if newValue.count > limit {
                    name = String(newValue.prefix(limit))
                }
            }
    }

    private var saveButton: some View {
        Button(action: save) {
            Text("Save")
                .font(.packerBody)
                .foregroundStyle(Color.packerBackground)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    Capsule().fill(isValid ? Color.packerPrimary : Color.packerPrimary.opacity(0.4))
                )
        }
        .buttonStyle(.packerPress)
        .disabled(!isValid)
        .accessibilityLabel("Save")
    }

    private func save() {
        guard isValid else { return }
        pack.name = trimmedName
        pack.imageAssetName = selectedImage
        pack.updatedAt = .now
        HapticManager.selection()
        dismiss()
    }
}

private struct EditPackPreviewHarness: View {
    @Query(sort: \Pack.sortOrder) private var packs: [Pack]

    var body: some View {
        if let first = packs.first {
            EditPackView(pack: first)
        } else {
            Text("No sample pack")
        }
    }
}

#Preview {
    EditPackPreviewHarness()
        .modelContainer(SampleData.previewContainer())
}
