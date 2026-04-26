import SwiftUI
import UIKit

final class PressScaleButton: UIButton {
    override var isHighlighted: Bool {
        didSet {
            let scale: CGFloat = isHighlighted ? 0.96 : 1.0
            UIView.animate(
                withDuration: 0.1,
                delay: 0,
                options: [.beginFromCurrentState, .allowUserInteraction, .curveEaseOut],
                animations: { self.transform = CGAffineTransform(scaleX: scale, y: scale) }
            )
        }
    }
}

final class BackspaceUITextField: UITextField {
    var onBackspaceOnEmpty: (() -> Void)?

    override func deleteBackward() {
        let isEmpty = (text ?? "").isEmpty
        super.deleteBackward()
        if isEmpty { onBackspaceOnEmpty?() }
    }
}

extension Notification.Name {
    static let backspaceTextFieldFocusRequest = Notification.Name("BackspaceTextField.focusRequest")
}

struct BackspaceTextField: UIViewRepresentable {
    var id: UUID
    @Binding var text: String
    var font: UIFont
    var textColor: UIColor
    var tintColor: UIColor
    var maxLength: Int
    var onSubmit: () -> Void
    var onBackspaceOnEmpty: () -> Void
    var onFocusChange: (Bool) -> Void

    static func requestFocus(id: UUID) {
        NotificationCenter.default.post(
            name: .backspaceTextFieldFocusRequest,
            object: nil,
            userInfo: ["id": id]
        )
    }

    func makeUIView(context: Context) -> BackspaceUITextField {
        let tf = BackspaceUITextField()
        tf.delegate = context.coordinator
        tf.font = font
        tf.textColor = textColor
        tf.tintColor = tintColor
        tf.autocapitalizationType = .sentences
        tf.autocorrectionType = .default
        tf.returnKeyType = .default
        tf.borderStyle = .none
        tf.backgroundColor = .clear
        tf.adjustsFontForContentSizeCategory = true
        tf.setContentHuggingPriority(.defaultLow, for: .horizontal)
        tf.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        tf.addTarget(context.coordinator, action: #selector(Coordinator.editingChanged(_:)), for: .editingChanged)
        tf.addTarget(context.coordinator, action: #selector(Coordinator.editingDidBegin(_:)), for: .editingDidBegin)
        tf.addTarget(context.coordinator, action: #selector(Coordinator.editingDidEnd(_:)), for: .editingDidEnd)
        tf.onBackspaceOnEmpty = { [weak coordinator = context.coordinator] in
            coordinator?.parent.onBackspaceOnEmpty()
        }
        tf.inputAccessoryView = context.coordinator.makeAccessoryToolbar()
        context.coordinator.attach(textField: tf)
        return tf
    }

    func updateUIView(_ uiView: BackspaceUITextField, context: Context) {
        context.coordinator.parent = self
        if uiView.text != text {
            uiView.text = text
        }
        uiView.font = font
        uiView.textColor = textColor
        uiView.tintColor = tintColor
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: BackspaceTextField
        weak var textField: BackspaceUITextField?
        private var observer: NSObjectProtocol?

        init(_ parent: BackspaceTextField) {
            self.parent = parent
            super.init()
            observer = NotificationCenter.default.addObserver(
                forName: .backspaceTextFieldFocusRequest,
                object: nil,
                queue: nil
            ) { [weak self] note in
                guard let self,
                      let id = note.userInfo?["id"] as? UUID,
                      id == self.parent.id,
                      let tf = self.textField else { return }
                if !tf.isFirstResponder {
                    tf.becomeFirstResponder()
                }
                let end = tf.endOfDocument
                tf.selectedTextRange = tf.textRange(from: end, to: end)
            }
        }

        deinit {
            if let observer { NotificationCenter.default.removeObserver(observer) }
        }

        func attach(textField: BackspaceUITextField) {
            self.textField = textField
        }

        func makeAccessoryToolbar() -> UIView {
            let container = UIView()
            container.backgroundColor = .clear

            let button = PressScaleButton(type: .custom)
            button.translatesAutoresizingMaskIntoConstraints = false
            let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold)
            button.setImage(UIImage(systemName: "keyboard.chevron.compact.down", withConfiguration: config), for: .normal)
            button.tintColor = AppAppearance.packerText
            button.backgroundColor = AppAppearance.packerSand
            button.layer.cornerRadius = 16
            button.layer.cornerCurve = .continuous
            button.adjustsImageWhenHighlighted = false
            button.accessibilityLabel = "Hide keyboard"
            button.addTarget(self, action: #selector(dismissKeyboardTapped), for: .touchUpInside)

            container.addSubview(button)
            NSLayoutConstraint.activate([
                button.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
                button.topAnchor.constraint(equalTo: container.topAnchor, constant: 8),
                button.widthAnchor.constraint(equalToConstant: 44),
                button.heightAnchor.constraint(equalToConstant: 44),
                container.bottomAnchor.constraint(equalTo: button.bottomAnchor, constant: 16),
            ])
            container.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 68)
            return container
        }

        @objc func dismissKeyboardTapped() {
            textField?.resignFirstResponder()
        }

        @objc func editingChanged(_ tf: UITextField) {
            let current = tf.text ?? ""
            if current.count > parent.maxLength {
                tf.text = String(current.prefix(parent.maxLength))
            }
            let final = tf.text ?? ""
            if parent.text != final {
                parent.text = final
            }
        }

        @objc func editingDidBegin(_ tf: UITextField) {
            parent.onFocusChange(true)
        }

        @objc func editingDidEnd(_ tf: UITextField) {
            parent.onFocusChange(false)
        }

        func textFieldShouldReturn(_ tf: UITextField) -> Bool {
            parent.onSubmit()
            return false
        }
    }
}
