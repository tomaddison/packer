import SwiftUI

struct ItemRow: View {
    let item: Item
    let onToggle: () -> Void
    var isOtherEditingActive: Bool = false
    var dismissKeyboard: () -> Void = {}
    var autoFocusOnAppear: Bool = false
    var onEmptyDismiss: (() -> Void)? = nil
    var onEditingChange: ((Bool) -> Void)? = nil
    var onSubmitNext: (() -> Void)? = nil

    @FocusState private var isEditing: Bool
    @State private var draft: String = ""
    @State private var didAutoFocus: Bool = false

    var body: some View {
        HStack(spacing: 6) {
            Button(action: onToggle) {
                Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(Color.packerPrimary)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)

            ZStack(alignment: .leading) {
                Text(item.name)
                    .font(.packerBody)
                    .foregroundStyle(Color.packerText)
                    .strikethrough(item.isChecked, color: Color.packerText.opacity(0.65))
                    .opacity(isEditing ? 0 : (item.isChecked ? 0.65 : 1))
                    .animation(nil, value: isEditing)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .allowsHitTesting(false)

                TextField("", text: $draft, axis: .vertical)
                    .font(.packerBody)
                    .foregroundStyle(Color.packerText)
                    .lineLimit(1...2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textInputAutocapitalization(.sentences)
                    .focused($isEditing)
                    .opacity(isEditing ? 1 : 0)
                    .animation(nil, value: isEditing)
                    .allowsHitTesting(isEditing)
                    .onSubmit { submitAndContinue() }
                    .onChange(of: draft) { _, newValue in
                        if newValue.contains("\n") {
                            draft = newValue.replacingOccurrences(of: "\n", with: "")
                            submitAndContinue()
                        } else if newValue.count > Constants.Validation.itemNameMaxLength {
                            draft = String(newValue.prefix(Constants.Validation.itemNameMaxLength))
                        }
                    }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 6)
            .contentShape(Rectangle())
            .onTapGesture { handleTextTap() }
        }
        .onAppear { autoFocusIfNeeded() }
        .onChange(of: isEditing) { _, focused in
            onEditingChange?(focused)
            if !focused { commit() }
        }
    }

    private func handleTextTap() {
        guard !isEditing else { return }
        if isOtherEditingActive {
            dismissKeyboard()
        } else {
            beginEditing()
        }
    }

    private func autoFocusIfNeeded() {
        guard autoFocusOnAppear, !didAutoFocus else { return }
        didAutoFocus = true
        draft = item.name
        // Defer to next runloop so the row is in the hierarchy before focusing.
        DispatchQueue.main.async { isEditing = true }
    }

    private func beginEditing() {
        draft = item.name
        isEditing = true
    }

    private func commit() {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            isEditing = false
            onEmptyDismiss?()
            return
        }
        if Item.isValid(name: trimmed) {
            item.name = trimmed
        }
        isEditing = false
    }

    private func submitAndContinue() {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            // Nothing to chain; treat as a normal commit.
            commit()
            return
        }
        if Item.isValid(name: trimmed) {
            item.name = trimmed
        }
        isEditing = false
        onSubmitNext?()
    }
}
