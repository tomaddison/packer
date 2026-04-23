import Foundation
import SwiftData

enum SampleData {
    @MainActor
    static func previewContainer() -> ModelContainer {
        let schema = Schema([Pack.self, Item.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)

        do {
            let container = try ModelContainer(for: schema, configurations: [configuration])
            seed(into: container.mainContext)
            return container
        } catch {
            fatalError("Could not create preview ModelContainer: \(error)")
        }
    }

    #if DEBUG
    // Wipes the store and reseeds when launched with -seedData. Debug only.
    @MainActor
    static func reseedIfRequested(_ context: ModelContext) {
        guard CommandLine.arguments.contains("-seedData") else { return }
        try? context.delete(model: Item.self)
        try? context.delete(model: Pack.self)
        try? context.save()
        seed(into: context)
    }
    #endif

    @MainActor
    private static func seed(into context: ModelContext) {
        typealias SeedItem = (name: String, isChecked: Bool, inWishlist: Bool, url: String?)

        let packs: [(name: String, imageAssetName: String, items: [SeedItem])] = [
            (
                "Festival FOH Rig",
                "packer_laptop_blue_01",
                [
                    ("XLR cables x8", true, false, nil),
                    ("Laptop + Dante card", true, false, nil),
                    ("Headphones", true, false, nil),
                    ("Backup USB stick", true, false, nil),
                    ("Comms headset", false, false, nil),
                    ("Multitool", false, false, nil),
                    ("Gaff tape", false, false, nil),
                    ("Sharpie and chinagraph", false, false, nil),
                    ("Spare fuse pack", false, false, nil),
                    ("Earplugs", false, false, nil),
                    ("Hi-vis vest", false, false, nil),
                    ("Snacks for the show", false, false, nil),
                    ("Pelicase for the laptop", false, true, "https://www.peli.com"),
                    ("Spare DI box", false, true, nil),
                    ("Heat shrink kit", false, true, nil)
                ]
            ),
            (
                "Wedding Shoot",
                "packer_camera_01",
                [
                    ("Body 1 + grip", true, false, nil),
                    ("Body 2", true, false, nil),
                    ("24-70 f2.8", false, false, nil),
                    ("70-200 f2.8", false, false, nil),
                    ("35mm prime", false, false, nil),
                    ("Speedlights x2", false, false, nil),
                    ("Pocket Wizards", false, false, nil),
                    ("SD cards, formatted", false, false, nil),
                    ("Spare batteries x6", false, false, nil),
                    ("Lens cloths", false, false, nil),
                    ("Card wallet", false, false, nil),
                    ("Step ladder", false, false, nil),
                    ("Water and snacks", false, false, nil),
                    ("Business cards", false, false, nil),
                    ("85mm f1.4", false, true, "https://www.wexphotovideo.com"),
                    ("Backup SSD", false, true, nil),
                    ("Second tripod", false, true, nil)
                ]
            ),
            (
                "Weekend Climbing",
                "packer_rucksack_black_01",
                [
                    ("Harness", false, false, nil),
                    ("Rope 60m", false, false, nil),
                    ("Quickdraws x12", false, false, nil),
                    ("Climbing shoes", false, false, nil),
                    ("Chalk bag", false, false, nil),
                    ("Belay device", false, false, nil),
                    ("Helmet", false, false, nil),
                    ("Guidebook", false, false, nil),
                    ("First aid kit", false, false, nil),
                    ("Second chalk bag", false, true, nil),
                    ("New approach shoes", false, true, "https://www.cotswoldoutdoor.com")
                ]
            ),
            (
                "Tokyo Trip",
                "packer_suitcase_navy_01",
                [
                    ("Passport", true, false, nil),
                    ("JR Pass voucher", true, false, nil),
                    ("Yen cash", true, false, nil),
                    ("Walking shoes", true, false, nil),
                    ("Pocket Wi-Fi pickup slip", true, false, nil),
                    ("Power adapter", false, false, nil),
                    ("Lightweight jacket", false, false, nil),
                    ("T-shirts x5", false, false, nil),
                    ("Underwear x6", false, false, nil),
                    ("Toiletries bag", false, false, nil),
                    ("Travel towel", false, false, nil),
                    ("Reading book", false, false, nil),
                    ("Sunglasses", false, false, nil),
                    ("Hotel printouts", false, false, nil),
                    ("IC card top up", false, false, nil),
                    ("Foldable tote for shopping", false, false, nil),
                    ("Pocket phrasebook", false, true, "https://www.lonelyplanet.com"),
                    ("Universal sink stopper", false, true, nil)
                ]
            ),
            (
                "School Run",
                "packer_satchel_brown_01",
                [
                    ("Lunchbox", false, false, nil),
                    ("Water bottle", false, false, nil),
                    ("Reading book", false, false, nil),
                    ("PE kit (Tuesday)", false, false, nil),
                    ("Permission slip", false, false, nil),
                    ("New name labels", false, true, nil)
                ]
            ),
            (
                "Ski Week",
                "packer_duffel_blue_01",
                [
                    ("Skis and poles", false, false, nil),
                    ("Boots", false, false, nil),
                    ("Helmet and goggles", false, false, nil),
                    ("Base layers x4", false, false, nil),
                    ("Mid layers x2", false, false, nil),
                    ("Ski socks x6", false, false, nil),
                    ("Glove liners", false, false, nil),
                    ("Sun cream and lip balm", false, false, nil),
                    ("Lift pass holder", false, false, nil),
                    ("Insurance card", false, false, nil),
                    ("Apres jacket", false, false, nil),
                    ("Boot bag", false, false, nil),
                    ("Painkillers", false, false, nil),
                    ("Heated insoles", false, true, "https://www.snowandrock.com"),
                    ("Avalanche transceiver", false, true, nil),
                    ("Better goggles", false, true, nil)
                ]
            ),
            (
                "Day Hike",
                "packer_packsack_orange_01",
                [
                    ("Water 2L", true, false, nil),
                    ("Sandwiches", true, false, nil),
                    ("Map and compass", true, false, nil),
                    ("Waterproof", true, false, nil),
                    ("Headtorch", true, false, nil),
                    ("Phone battery pack", true, false, nil),
                    ("Flapjack", true, false, nil),
                    ("Proper Silva compass", false, true, "https://www.silva.se")
                ]
            ),
            (
                "Cycle Commute",
                "packer_waterproof_blue_01",
                [
                    ("Lock", true, false, nil),
                    ("Lights, front and rear", true, false, nil),
                    ("Helmet", true, false, nil),
                    ("Spare tube", false, false, nil),
                    ("Multitool", false, false, nil),
                    ("Wet wipes", false, false, nil),
                    ("Better waterproof socks", false, true, "https://www.sealskinz.com")
                ]
            )
        ]

        for (packIndex, entry) in packs.enumerated() {
            let pack = Pack(name: entry.name, imageAssetName: entry.imageAssetName, sortOrder: packIndex)
            context.insert(pack)

            for (itemIndex, itemData) in entry.items.enumerated() {
                let item = Item(
                    name: itemData.name,
                    isChecked: itemData.isChecked,
                    inWishlist: itemData.inWishlist,
                    url: itemData.url,
                    sortOrder: itemIndex,
                    pack: pack
                )
                context.insert(item)
            }
        }
    }
}
