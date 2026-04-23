# Design

**Disciplined, not calm.** Packer is for people getting ready to go somewhere with stuff. The product feels prepared and ticked off, not soothing. Copy is direct: "Let's get packing.", "Ready to roll.", "All loaded."

**The yak earns its place.** The yak illustration is restraint, not mascot. It shows up in empty states and the all-packed footer. It does not narrate, gamify, or congratulate.

**Local-first by default.** No account, no network, no analytics. Data lives on device via SwiftData. Link previews are the only outbound traffic and only when the user pastes a URL.

**Reduce Motion is first-class.** Every animated state checks `@Environment(\.accessibilityReduceMotion)`. Pack reorder, item check toggles, sheet transitions all degrade to the static state when the user has it on.

**New things go to the top.** New Packs and new Items sort to the top of their list (`sortOrder = min - 1`). The user always sees what they just made; the input field stays focused.

---

**Typography:** PilatWide-Black is reserved for the PACKER wordmark only and is always uppercase. Everything else (titles, headlines, item names, captions) uses the Aspekta family.

| Role     | Font            | Size | Notes                  |
| -------- | --------------- | ---- | ---------------------- |
| Logo     | PilatWide-Black | 24   | Wordmark only          |
| Title    | Aspekta-700     | 28   | Hero headers           |
| Headline | Aspekta-700     | 20   | Section headers        |
| Body     | Aspekta-600     | 17   | Item names, body copy  |
| Caption  | Aspekta-500     | 14   | Counts, secondary copy |
| Small    | Aspekta-500     | 12   | Footnotes, metadata    |

---

## Core palette

| Name              | Hex      | Usage                                              |
| ----------------- | -------- | -------------------------------------------------- |
| packerBackground  | #EDECE5  | App background; text on packerSecondary            |
| packerPrimary     | #3F4E30  | Primary brand green; FAB, packed-state accents     |
| packerText        | #141217  | Default text colour and tint                       |
| packerSecondary   | #634990  | Secondary actions and highlights                   |
| packerSand        | #DCDCD3  | Toolbar squircles, secondary action pills          |
| packerDestructive | #D7263D  | Delete confirmations                               |

**Pairing rule:** text on `packerSecondary` uses `packerBackground`; text on everything else uses `packerText`.

---

## Launch palette

The launch storyboard uses a separate two-colour set (`LaunchBackground`, `LaunchPrimary`) defined in `Assets.xcassets`. They mirror the brand-inverted launch treatment (yak in cream on a primary-green ground) and exist as asset catalog colours so the storyboard can reference them without going through the SwiftUI extension.
