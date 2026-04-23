import SwiftUI

extension RoundedRectangle {
    static func packer() -> RoundedRectangle {
        RoundedRectangle(cornerRadius: Constants.Shape.cornerRadius, style: .continuous)
    }
}
