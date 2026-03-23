import Foundation
import Combine

final class NotesStore: ObservableObject {
    @Published var notes: [Note] = Note.samples

    func add(_ note: Note) {
        notes.insert(note, at: 0)   // newest first
    }
}
