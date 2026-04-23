# Architecture

The project is organised by feature.

```
Packer/
├── App/                          # App shell and global wiring
│   ├── PackerApp.swift           # @main entry; ModelContainer; DEBUG reseed gate
│   ├── RootView.swift            # Top-level host; light scheme lock; tint
│   ├── AppAppearance.swift       # UIKit nav bar / toolbar / bar button styling
│   └── Constants.swift           # Validation limits, layout, corner radii
│
├── Models/                       # SwiftData models
│   ├── Pack.swift                # Pack: name, image, sortOrder, items relationship
│   ├── Item.swift                # Item: name, isChecked, inWishlist, link metadata
│   └── BagImage.swift            # Asset catalog enum for the 20 bag illustrations
│
├── Services/                     # Stateless utilities and side-effect helpers
│   ├── HapticManager.swift       # Wraps UIImpactFeedbackGenerator
│   ├── LinkMetadataService.swift # LPMetadataProvider with HTML fallback
│   └── SampleData.swift          # Seed packs for previews and -seedData launch flag
│
├── Components/                   # Reusable view fragments
│   ├── YakIllustration.swift     # Tintable yak asset
│   ├── EmptyStateView.swift      # Yak + headline + optional CTA
│   ├── AllPackedFooter.swift     # "All loaded. Ready to roll." beat
│   ├── PackerFAB.swift           # Bottom-right floating action button
│   ├── ToolbarSquircle.swift     # Sand-pill toolbar button
│   └── SandActionButton.swift    # Full-width sand pill for secondary actions
│
├── Extensions/                   # Design tokens and cross-cutting helpers
│   ├── Color+Packer.swift        # Named palette + hex initialiser
│   ├── Font+Packer.swift         # Typography scale
│   ├── Shape+Packer.swift        # RoundedRectangle.packer() (16pt radius)
│   └── ButtonStyle+Packer.swift  # PressScaleButtonStyle / .packerPress
│
├── Features/                     # One folder per feature surface
│   ├── Packs/                    # Home grid and pack creation / editing
│   │   ├── PackListView.swift
│   │   ├── PackCard.swift
│   │   ├── NewPackSetupView.swift
│   │   ├── EditPackView.swift
│   │   ├── BagImageCarousel.swift
│   │   └── PackReorderGrid.swift # UIViewRepresentable wrapping UICollectionView
│   │
│   └── PackDetail/               # Item list, wishlist, item editing
│       ├── PackDetailView.swift
│       ├── ItemRow.swift
│       ├── WishlistView.swift
│       └── WishlistItemSheet.swift
│
├── Resources/
│   ├── Fonts/                    # PilatWide-Black, Aspekta 500/600/700
│   └── LaunchScreen.storyboard   # Brand-inverted launch screen
│
├── Assets.xcassets/              # Bag illustrations, yak, app icon, launch colours
└── Info.plist
```

Repo-level docs (`Docs/DESIGN.md`, `Docs/ARCHITECTURE.md`, `Docs/TODO.md`) sit alongside `Packer.xcodeproj`, not inside the source root.

State is held in SwiftUI views via `@State`, `@Query`, and `@Environment`. There is no per-feature ViewModel layer; state lives where it is used. SwiftData's `ModelContainer` is created in `PackerApp.init()` and injected via `.modelContainer()` on the `WindowGroup`.
