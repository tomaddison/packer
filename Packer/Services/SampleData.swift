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
                    ("Pelicase for the laptop", false, true, "https://www.peli.com/eu/en/product/cases/laptop-case/protector/1490/"),
                    ("Spare DI box", false, true, "https://www.thomannmusic.com/radial_engineering_jdi.htm"),
                    ("Heat shrink kit", false, true, "https://uk.rs-online.com/web/p/heat-shrink-tubing/0397679")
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
                    ("85mm f1.4", false, true, "https://www.wexphotovideo.com/sigma-85mm-f1-4-dg-dn-lens-sony-e-fit-1747770/"),
                    ("Backup SSD", false, true, "https://www.sandisk.com/products/ssd/external-ssd/portable-ssd-sandisk-extreme-pro-usb-3-2"),
                    ("Second tripod", false, true, "https://www.manfrotto.com/global-en/befree-advanced-aluminum-travel-tripod-twist-ball-head-mkbfrta4bk-bhus/"),
                    ("Profoto B10X off camera flash", false, true, "https://profoto.com/int/b10x"),
                    ("Peak Design Slide strap", false, true, "https://www.peakdesign.com/products/slide"),
                    ("Holdfast MoneyMaker harness", false, true, "https://holdfastgear.com/products/bridle-leather-money-maker-luxury-leather-multi-camera-strap"),
                    ("Godox AD200 Pro", false, true, "https://www.godox.com/product-d/AD200Pro.html"),
                    ("DJI Mavic 3 Pro", false, true, "https://store.dji.com/product/dji-mavic-3-pro")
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
                    ("Second chalk bag", false, true, "https://www.cotswoldoutdoor.com/p/black-diamond-mojo-chalk-bag-H43D390021.html"),
                    ("New approach shoes", false, true, "https://www.cotswoldoutdoor.com/p/la-sportiva-mens-tx4-shoes-B22AAB0041.html")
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
                    ("Pocket phrasebook", false, true, "https://shop.lonelyplanet.com/products/japanese-phrasebook-dictionary"),
                    ("Universal sink stopper", false, true, "https://www.lakeland.co.uk/24662/kitchen-sink-stopper-replacement-plug-for-sinks")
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
                    ("New name labels", false, true, "https://www.mynametags.com/colour-iron-on-name-labels")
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
                    ("Heated insoles", false, true, "https://www.snowandrock.com/brands/thermic.html"),
                    ("Avalanche transceiver", false, true, "https://backcountryaccess.com/en-us/c/rescue-gear/avalanche-beacons/"),
                    ("Better goggles", false, true, "https://www.smithoptics.com/en-us/products/4d-mag")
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
