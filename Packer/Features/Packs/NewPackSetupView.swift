import SwiftUI
import SwiftData

struct NewPackSetupView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Pack.sortOrder) private var allPacks: [Pack]

    @State private var phase: Phase = .setup
    @State private var createdPack: Pack?
    @State private var selectedImage: String = BagImage.default
    @State private var name: String = ""

    private enum Phase { case setup, detail }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        ZStack {
            switch phase {
            case .setup:
                setupPhase
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing),
                        removal: .move(edge: .leading)
                    ))
            case .detail:
                if let createdPack {
                    PackDetailView(pack: createdPack)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing),
                            removal: .move(edge: .leading)
                        ))
                }
            }
        }
        .animation(.snappy(duration: 0.28), value: phase)
    }

    // MARK: - Setup phase

    private var setupPhase: some View {
        VStack(spacing: 24) {
            topBar
            BagImageCarousel(selection: $selectedImage)
            titleField
                .padding(.horizontal, Constants.Layout.standardPadding)
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.packerBackground.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            nextButton
                .padding(.horizontal, Constants.Layout.standardPadding)
                .padding(.bottom, 12)
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            Button {
                dismiss()
            } label: {
                ToolbarSquircle(systemImage: "chevron.left")
            }
            .buttonStyle(.packerPress)
            .accessibilityLabel("Back")

            Spacer()
        }
        .padding(.horizontal, Constants.Layout.standardPadding)
    }

    private var titleField: some View {
        TextField("Untitled Pack", text: $name)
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

    private var nextButton: some View {
        Button(action: advance) {
            Text("Next")
                .font(.packerBody)
                .foregroundStyle(Color.packerBackground)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Capsule().fill(Color.packerPrimary))
        }
        .buttonStyle(.packerPress)
        .accessibilityLabel("Next")
    }

    // MARK: - Actions

    private func advance() {
        HapticManager.selection()
        let finalName = trimmedName.isEmpty ? "Untitled Pack" : trimmedName
        let nextSortOrder = (allPacks.map(\.sortOrder).min() ?? 0) - 1
        let newPack = Pack(
            name: finalName,
            imageAssetName: selectedImage,
            sortOrder: nextSortOrder
        )
        modelContext.insert(newPack)
        createdPack = newPack
        phase = .detail
    }
}

#Preview {
    NavigationStack {
        NewPackSetupView()
    }
    .modelContainer(SampleData.previewContainer())
}
