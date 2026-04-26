# Packer

### The packing list app built for the long haul.

Packer is an iOS app for people who pack the same stuff over and over. Sound techs loading out for a festival, photographers heading to a shoot, families going on holiday. You make a list once (a **Pack**), tick things off as you load up, and reset it when you get home, ready for the next trip.

Our mascot is the humble yak. For thousands of years, yaks have carried human gear across the Himalayas. Loaded up at dawn, unloaded at camp, loaded again the next morning. Some routines never change. Packer makes sure nothing gets left behind.

<img width="1400" height="735" alt="hero" src="https://github.com/user-attachments/assets/dfdd2b62-898b-422b-824e-033cf77eb329" />

---

## Features

- **Packs** - Create reusable packing lists, one per activity or trip. Choose a custom bag illustration for your pack.
- **Items** - Add items to a Pack. Tapping return immediately starts a new entry.
- **Loading** - Check items off as they are packed.
- **Wishlists** - Create lists of items you'd like to have in your pack someday. Share wishlist links with anybody.
- **Reset** - Clear all checked states on a Pack to prepare it for the next trip.
- **Local-first** - No account, no network requests, no analytics. All data is stored on device.

---

## Stack

| Layer         | Technology                              |
| ------------- | --------------------------------------- |
| UI            | SwiftUI                                 |
| Persistence   | SwiftData                               |
| Reorder grid  | UICollectionView (UIViewRepresentable)  |
| Link previews | LPMetadataProvider + HTML fallback      |
| Haptics       | UIImpactFeedbackGenerator               |
| Fonts         | PilatWide-Black, Aspekta 500/600/700    |
| Min iOS       | iOS 17                                  |
| Backend       | None                                    |

---

## Getting Started

1. Clone the repository
2. Open `Packer.xcodeproj` in Xcode 16 or later
3. Select a simulator or physical device running iOS 17+
4. Build and run with `⌘R`

No external dependencies or package manager setup required. Everything uses native Apple frameworks.

---

## Docs

- [`Docs/DESIGN.md`](Docs/DESIGN.md) - design principles, typography, and colour palette
- [`Docs/ARCHITECTURE.md`](Docs/ARCHITECTURE.md) - project structure and module overview
- [`Docs/TODO.md`](Docs/TODO.md) - roadmap and planned features
