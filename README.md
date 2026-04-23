# 🐂 Packer

## The packing list app built for the long haul.

Packer is an iOS app for gear-carrying people who never want to forget what they need. Touring sound techs loading out for a festival, photographers heading to a shoot, families packing for a holiday. Each activity gets a reusable, organised packing list (a **Pack**) that you tick off as you load out and reset when you get home.

The app's identity is built around the yak: the original pack animal, a creature that has carried human gear across the world's highest terrain for ten thousand years without complaint. Disciplined, prepared, reliable, quietly capable.

---

## Features

- **Packs** - named, reusable packing lists for every activity or trip type, reorderable on a single home screen
- **Items** - typed in fast; the input field stays focused and the return key chains a fresh row below
- **Loading state** - tap to check off as you pack; checked items separate visually so what is left is obvious
- **Wishlists** - per-pack wishlist with link previews, ready to promote into the Pack itself
- **Reset** - one tap plus a confirmation when you return; the Pack is ready for the next trip
- **Local-first** - no account, no network, no analytics; data lives on device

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
