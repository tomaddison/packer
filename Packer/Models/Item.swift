import Foundation
import SwiftData

@Model
final class Item {
    @Attribute(.unique) var id: UUID
    var name: String
    var isChecked: Bool
    var inWishlist: Bool = false
    var url: String?
    var linkTitle: String?
    @Attribute(.externalStorage) var linkImageData: Data?
    var sortOrder: Int
    var createdAt: Date
    var pack: Pack?

    init(
        id: UUID = UUID(),
        name: String,
        isChecked: Bool = false,
        inWishlist: Bool = false,
        url: String? = nil,
        linkTitle: String? = nil,
        linkImageData: Data? = nil,
        sortOrder: Int,
        createdAt: Date = .now,
        pack: Pack? = nil
    ) {
        self.id = id
        self.name = name
        self.isChecked = isChecked
        self.inWishlist = inWishlist
        self.url = url
        self.linkTitle = linkTitle
        self.linkImageData = linkImageData
        self.sortOrder = sortOrder
        self.createdAt = createdAt
        self.pack = pack
    }

    static func isValid(name: String) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed.count <= Constants.Validation.itemNameMaxLength
    }

    static func normalizedURL(from raw: String) -> URL? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let candidate = trimmed.contains("://") ? trimmed : "https://\(trimmed)"
        return URL(string: candidate)
    }
}
