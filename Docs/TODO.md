# Packer: Roadmap

Features planned for upcoming releases.

---

## TestFlight

The MVP build, load, reset loop is shipped. These are the last items before the first TestFlight upload.

- Fill in the App Store Connect privacy nutrition label (no data collected, no tracking)
- Manual QA pass on a real device with 3+ Packs and 30+ items: build, load, reset, drag-reorder, delete, edit
- Founder dogfooding: Tom uses Packer for one real personal trip end to end and notes friction
- Archive and upload the first TestFlight build, add internal testers, confirm installable

---

## Pack Duplication

Quick way to spin up a new Pack from an existing one without retyping the full kit list.

- Add "Duplicate" to the Pack row context menu on the home screen
- Clone the items as unchecked and append " Copy" to the name
- Place the duplicate at the top of the grid (sortOrder = min - 1)

---

## Pack Templates

Curated starter Packs so a first-time user is not staring at an empty list.

- Seed templates: Festival FOH Rig, Weekend Climbing Trip, Wedding Photography Kit, Ski Trip, Japan Holiday, School Run Bag
- Show a template picker from the create-Pack sheet
- Choosing a template seeds the Pack with its items

---

## iCloud Sync

Packs and items move between devices via the user's own iCloud account. No server.

- Migrate `ModelConfiguration` to a CloudKit-backed container
- Write a VersionedSchema + MigrationPlan and verify it against existing local stores
- Test multi-device handover: edit on iPhone, see on iPad

---

## Pre-Trip Reminders

A quiet nudge a day or two before a trip so the Pack actually gets used.

- Per-Pack reminder: trip date plus lead time (e.g. "remind me 2 days before")
- Local notifications only, no server component
- Respect the notification authorisation flow and Settings toggles

---

## Trip History

A lightweight log of when a Pack was used and what almost got forgotten.

- Capture a timestamp on each reset
- Record which items were still unchecked at reset time as "missing on this trip"
- Surface inside Pack detail under a "History" section

---

## Inventory

A reusable kit list that Pack items can link to, so weights and notes live in one place.

- Create `InventoryItem` SwiftData model: name, weight (grams, optional), notes, optional photo reference
- Build a dedicated Inventory screen with searchable list and full CRUD
- When adding to a Pack, optionally pick from inventory; otherwise create a free-text item
- "Add to inventory" action on existing Pack items, which creates and links an `InventoryItem`
- Show total Pack weight in the detail header, with a "+ N unweighed" indicator
- Free-form tags on inventory entries with a tag filter on the list

---

## Sharing

Get a Pack out of the app and into a crew sheet, a message, or another Packer user's hands.

- Export a Pack as plain text via the share sheet, grouped by checked state
- Export a Pack as a printable, branded PDF (yak watermark, palette colours)
- Encode a Pack as a deep link; receiving Packer user gets a preview and "Add to my Packs" action

---

## Collaboration

Two or more people working off the same Pack during a trip.

- Sign in with Apple as a gate before any collaborative editing
- CloudKit shared records: owner invites editors / viewers
- Real-time-ish sync of item check state during a shared trip
- Document and test conflict handling

---

## Community Templates

In-app gallery of shared template Packs. Only build if there is clear demand from earlier phases.

- Browse, preview, and import community-submitted templates
- Moderation and reporting flow

---

*This file is living. Update when scope changes; keep it honest about what's actually planned vs. shipped.*
