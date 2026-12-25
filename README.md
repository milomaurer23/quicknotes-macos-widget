# QuickNotes — macOS Menu Bar Reflection Widget

Daily reflection notes that live in your menu bar. Punch out, quick notes about what you accomplished, and track the past week's reflections.

## Features

- **Today's reflection** — Text editor for daily thoughts/wins
- **Past 7 days** — Quick-scroll through recent reflections
- **One-click save** — Save to local database instantly
- **Delete notes** — Click ✕, then confirm with "Delete"

## Build & Run

Requires macOS 14 (Sonoma) or later.

1. Open `QuickNotes.xcodeproj`
2. Cmd+R to build & run
3. Menu bar icon appears (notepad symbol)

## Use Case

Perfect companion to **Timekeeper**:
1. Punch out from work (Timekeeper)
2. Click notes widget
3. Type what you accomplished (QuickNotes)
4. Done — both logged for the day

## Data

Notes are stored with SwiftData in `~/Library/Application Support/com.vibecodingprojects.quicknotes/QuickNotes.store` (plus `-shm` / `-wal` files next to it).

Earlier versions used SwiftData's default `~/Library/Application Support/default.store`, a generic file other apps can share. On first launch the app copies any notes from there into its own store. The old file is left untouched; once your notes show up, you can delete `default.store` and its `-shm` / `-wal` files if no other app uses them.
