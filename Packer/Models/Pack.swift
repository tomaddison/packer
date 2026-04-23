import Foundation
import SwiftData

@Model
final class Pack {
    @Attribute(.unique) var id: UUID
    var name: String
    var imageAssetName: String
    var createdAt: Date
    var updatedAt: Date
    var sortOrder: Int

    @Relationship(deleteRule: .cascade, inverse: \Item.pack)
    var items: [Item] = []

    init(
        id: UUID = UUID(),
        name: String,
        imageAssetName: String = BagImage.default,
        sortOrder: Int,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.imageAssetName = imageAssetName
        self.sortOrder = sortOrder
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    static func isValid(name: String) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed.count <= Constants.Validation.packNameMaxLength
    }
}
