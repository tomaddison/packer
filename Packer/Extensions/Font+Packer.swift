import SwiftUI

extension Font {
    // Logo - PilatWide-Black, uppercase only, wordmark only. Persistent header size.
    static let packerLogo = Font.custom("PilatWide-Black", size: 24, relativeTo: .title)

    // Display and headings - Aspekta-700
    static let packerTitle    = Font.custom("Aspekta-700", size: 28, relativeTo: .title)
    static let packerHeadline = Font.custom("Aspekta-700", size: 20, relativeTo: .headline)

    // Body - Aspekta
    static let packerBody    = Font.custom("Aspekta-600", size: 17, relativeTo: .body)
    static let packerCaption = Font.custom("Aspekta-500", size: 14, relativeTo: .subheadline)
    static let packerSmall   = Font.custom("Aspekta-500", size: 12, relativeTo: .caption)
}
