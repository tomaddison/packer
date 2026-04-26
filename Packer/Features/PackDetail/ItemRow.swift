import SwiftUI
import UIKit

struct ItemRow: View {
    let item: Item
    let onToggle: () -> Void
    @Binding var focusedItemID: UUID?
    var autoFocusOnAppear: Bool = false
    var onEmptyDismiss: (() -> Void)? = nil
    var onSubmitNext: (() -> Void)? = nil
    var onBackspaceOnEmpty: (() -> Void)? = nil

    @State private var draft: String = ""
    @State private var didAutoFocus: Bool = false

    private static let itemUIFont = UIFont(name: "Aspekta-600", size: 19)
        ?? UIFont.systemFont(ofSize: 19, weight: .semibold)
    private static let itemFont = Font.custom("Aspekta-600", size: 19, relativeTo: .body)

    private var isEditing: Bool { focusedItemID == item.id }

    var body: some View {
        HStack(spacing: 8) {
            Button(action: onToggle) {
                checkbox
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.packerPress)

            ZStack(alignment: .leading) {
                Text(item.name)
                    .font(Self.itemFont)
                    .foregroundStyle(Color.packerText)
                    .strikethrough(item.isChecked, color: Color.packerText.opacity(0.65))
                    .opacity(isEditing ? 0 : (item.isChecked ? 0.65 : 1))
                    .animation(nil, value: isEditing)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .allowsHitTesting(false)

                BackspaceTextField(
                    id: item.id,
                    text: $draft,
                    font: Self.itemUIFont,
                    textColor: AppAppearance.packerText,
                    tintColor: AppAppearance.packerPrimary,
                    maxLength: Constants.Validation.itemNameMaxLength,
                    onSubmit: { submitAndContinue() },
                    onBackspaceOnEmpty: { handleBackspaceOnEmpty() },
                    onFocusChange: { focused in handleFocusChange(focused) }
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .opacity(isEditing ? 1 : 0)
                .animation(nil, value: isEditing)
                .allowsHitTesting(isEditing)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 2)
            .contentShape(Rectangle())
            .onTapGesture { handleTextTap() }
        }
        .onAppear { autoFocusIfNeeded() }
    }

    @ViewBuilder
    private var checkmarkSymbol: some View {
        let base = Image(systemName: "checkmark")
            .font(.system(size: 16, weight: .bold))
            .foregroundStyle(Color.packerBackground)
        if #available(iOS 26.0, *) {
            base.symbolEffect(.drawOn, options: .speed(2.5), isActive: !item.isChecked)
        } else {
            base.opacity(item.isChecked ? 1 : 0)
        }
    }

    private var checkbox: some View {
        let shape = RoundedRectangle(cornerRadius: 8, style: .continuous)
        return ZStack {
            shape
                .fill(item.isChecked ? Color.packerPrimary : Color.clear)
            shape
                .strokeBorder(Color.packerPrimary, lineWidth: 2)
            checkmarkSymbol
        }
        .frame(width: 26, height: 26)
        .animation(nil, value: item.isChecked)
    }

    private func handleTextTap() {
        guard !isEditing else { return }
        draft = item.name
        BackspaceTextField.requestFocus(id: item.id)
    }

    private func autoFocusIfNeeded() {
        guard autoFocusOnAppear, !didAutoFocus else { return }
        didAutoFocus = true
        draft = item.name
        BackspaceTextField.requestFocus(id: item.id)
    }

    private func handleFocusChange(_ focused: Bool) {
        if focused {
            if focusedItemID != item.id { focusedItemID = item.id }
            if draft != item.name { draft = item.name }
        } else {
            commit()
            if focusedItemID == item.id { focusedItemID = nil }
        }
    }

    private func commit() {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            onEmptyDismiss?()
            return
        }
        if Item.isValid(name: trimmed) {
            item.name = trimmed
        }
    }

    private func submitAndContinue() {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            commit()
            return
        }
        if Item.isValid(name: trimmed) {
            item.name = trimmed
        }
        onSubmitNext?()
    }

    private func handleBackspaceOnEmpty() {
        guard draft.isEmpty else { return }
        onBackspaceOnEmpty?()
    }
}
