import SwiftUI
import SwiftData

@main
struct QuickNotesApp: App {
    @State var viewModel = QuickNotesViewModel()

    let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try NoteStore.makeContainer()
        } catch {
            fatalError("Could not initialize ModelContainer: \(error)")
        }
        NoteStore.importLegacyNotesIfNeeded(into: modelContainer)
    }

    var body: some Scene {
        MenuBarExtra(content: {
            QuickNotesView()
                .environment(viewModel)
                .modelContainer(modelContainer)
        }, label: {
            Image(systemName: "note.text")
        })
        // The default .menu style renders content as menu items, so the TextEditor can't take input.
        .menuBarExtraStyle(.window)
    }
}

/// Where notes live on disk. The app isn't sandboxed, so SwiftData's default store would be
/// ~/Library/Application Support/default.store, a generic file any other unsandboxed SwiftData app
/// using the default configuration would also open. Keep notes in an app-specific folder instead.
@MainActor
enum NoteStore {
    private static let legacyImportDoneKey = "didImportLegacyDefaultStore"

    static var storeURL: URL {
        URL.applicationSupportDirectory
            .appending(path: "com.vibecodingprojects.quicknotes", directoryHint: .isDirectory)
            .appending(path: "QuickNotes.store")
    }

    /// Where earlier versions saved notes.
    static var legacyStoreURL: URL {
        URL.applicationSupportDirectory.appending(path: "default.store")
    }

    static func makeContainer() throws -> ModelContainer {
        try FileManager.default.createDirectory(
            at: storeURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        return try ModelContainer(for: DailyNote.self, configurations: ModelConfiguration(url: storeURL))
    }

    /// Copies notes from the old shared default.store into the app's own store, once. The old file is
    /// opened read-only and never modified or deleted, since another app may also be using it.
    static func importLegacyNotesIfNeeded(into container: ModelContainer) {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: legacyImportDoneKey) else { return }

        guard FileManager.default.fileExists(atPath: legacyStoreURL.path(percentEncoded: false)) else {
            defaults.set(true, forKey: legacyImportDoneKey)
            return
        }

        do {
            let legacyConfig = ModelConfiguration(url: legacyStoreURL, allowsSave: false)
            let legacyContainer = try ModelContainer(for: DailyNote.self, configurations: legacyConfig)
            let legacyNotes = try ModelContext(legacyContainer).fetch(FetchDescriptor<DailyNote>())

            let context = container.mainContext
            // Skip notes already imported, in case an earlier attempt saved some before failing.
            let existingIDs = Set(try context.fetch(FetchDescriptor<DailyNote>()).map(\.id))
            for old in legacyNotes where !existingIDs.contains(old.id) {
                let note = DailyNote(date: old.date, text: old.text)
                note.id = old.id
                note.createdAt = old.createdAt
                context.insert(note)
            }
            try context.save()
            defaults.set(true, forKey: legacyImportDoneKey)
        } catch {
            // Leave the flag unset so the import is retried on the next launch.
            print("Could not import notes from \(legacyStoreURL.path(percentEncoded: false)): \(error)")
        }
    }
}
