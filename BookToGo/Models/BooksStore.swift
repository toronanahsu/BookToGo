import Foundation
import Combine

final class BooksStore: ObservableObject {
    @Published var books: [Book] = Book.samples

    func add(_ book: Book) {
        books.insert(book, at: 0)
    }

    /// Accumulates timer seconds and recalculates progress.
    func addSession(bookId: UUID, seconds: Int) {
        guard seconds > 0,
              let i = books.firstIndex(where: { $0.id == bookId }) else { return }
        books[i].totalSecondsRead  += seconds
        books[i].lastSessionSeconds = seconds
        books[i].progress = min(1.0, Double(books[i].totalSecondsRead)
                                     / books[i].estimatedTotalSeconds)
        if books[i].status == .onHold { books[i].status = .reading }
    }

    /// Marks a book as finished with today's date.
    func markFinished(bookId: UUID) {
        guard let i = books.firstIndex(where: { $0.id == bookId }) else { return }
        books[i].status       = .finished
        books[i].progress     = 1.0
        books[i].finishedDate = Date()
    }

    /// Resets a finished book for re-reading.
    func readAgain(bookId: UUID) {
        guard let i = books.firstIndex(where: { $0.id == bookId }) else { return }
        books[i].status             = .reading
        books[i].progress           = 0.0
        books[i].totalSecondsRead   = 0
        books[i].lastSessionSeconds = 0
        books[i].finishedDate       = nil
    }

    /// Moves a book to any status (without the finished-date logic).
    func moveStatus(bookId: UUID, to newStatus: BookStatus) {
        guard let i = books.firstIndex(where: { $0.id == bookId }) else { return }
        books[i].status = newStatus
        if newStatus == .finished {
            books[i].progress     = 1.0
            books[i].finishedDate = Date()
        }
    }

    /// Permanently removes a book from the library.
    func remove(bookId: UUID) {
        books.removeAll { $0.id == bookId }
    }
}

// MARK: - Sample Data
extension Book {

    static let samples: [Book] = [

        // MARK: Reading
        Book(
            title: "The Psychology of Money",
            author: "Morgan Housel",
            year: 2021,
            status: .reading,
            progress: 0.64,
            coverURL: "https://lh3.googleusercontent.com/aida/ADBb0ujUePXtUjbGDzRXK5zaDkqtwNqgfbyccBHTLqGruZ_tS7OruNN18Y5BqRyMYC686yusaIz87qBO2PDmhui-pKa06D-B1yvRdid8mKxNnOKv89qgiu_povsZqlUQS7btfgsVKJgzzn1rS5GX-sIrkD3mNQxdz6WvtkczpYhFfcRFBfliFJZonVqk-OZnmjU90LS24jINHFKrCqBOlzCV74_CGuPlOnfD-XI3dvsLFYbq51R3lc2ySCWZAXInqlfVPdXM_MEv3YRBaQ",
            cardOpacity: 1.0,
            category: "Finance / Psychology",
            isbn: "978-0857197689",
            synopsis: "Timeless lessons on wealth, greed, and happiness.",
            authorBio: "A former columnist at The Wall Street Journal and The Motley Fool, Morgan Housel is a partner at The Collaborative Fund.",
            lastSessionAgo: "42m ago",
            totalSecondsRead: 11520,
            lastSessionSeconds: 2520,
            totalPages: 256
        ),
        Book(
            title: "The Modern Archivist",
            author: "Soren K. Whittaker",
            year: 2023,
            status: .reading,
            progress: 0.42,
            coverURL: "https://lh3.googleusercontent.com/aida-public/AB6AXuAYLOGD_7uQt4gYc1ttBSWqsx-vgFSYIuDSsXtxxp56CTHFrx7_slXtRanXEHh5eI4sUEUKB3R-W0_zVm0MXA8IW8DyAjrZprlWus-9TbaxdSvkFqqH7kiLLYY2mgk17IOSGfbXcRUxHYfxTnqSzelSESqHHiWkWdtl_muZgx9dKR1Ke2buymqOWxIqW64LpVXUYEaRsD9_1aqldTW4OFZKFTIgLWx5sGvme8cRkXoeD4O8QnqkRQ6be8mZ24OBWOLSEcY9x2eEX4hQ",
            cardOpacity: 0.9,
            category: "History / Culture",
            synopsis: "A sweeping account of archival tradition.",
            lastSessionAgo: "2h ago",
            totalSecondsRead: 7560,
            lastSessionSeconds: 7200,
            totalPages: 320
        ),

        // MARK: Wishlist
        Book(
            title: "Thinking, Fast and Slow",
            author: "Daniel Kahneman",
            year: 2011,
            status: .wishlist,
            progress: 0.0,
            coverURL: "",
            cardOpacity: 1.0,
            category: "Psychology",
            isbn: "978-0374533557",
            synopsis: "A groundbreaking tour of the mind and explains the two systems that drive the way we think.",
            totalPages: 499
        ),
        Book(
            title: "Deep Work",
            author: "Cal Newport",
            year: 2016,
            status: .wishlist,
            progress: 0.0,
            coverURL: "",
            cardOpacity: 1.0,
            category: "Productivity",
            synopsis: "Rules for focused success in a distracted world.",
            totalPages: 296
        ),

        // MARK: Finished
        Book(
            title: "Atomic Habits",
            author: "James Clear",
            year: 2018,
            status: .finished,
            progress: 1.0,
            coverURL: "",
            cardOpacity: 1.0,
            category: "Self-Improvement",
            synopsis: "An easy and proven way to build good habits and break bad ones.",
            totalSecondsRead: 18000,
            totalPages: 320,
            finishedDate: Calendar.current.date(byAdding: .day, value: -12, to: Date())
        ),

        // MARK: On Hold
        Book(
            title: "Vellum & Ink",
            author: "Marcus Aurelius Thorne",
            year: 2019,
            status: .onHold,
            progress: 0.08,
            coverURL: "https://lh3.googleusercontent.com/aida-public/AB6AXuAGdtN6RwaKZm8qyuQfbTudVMHFd5k2O5cmbn1ZdZUIP0gRD-TqtpwioZbRj4lPQA9_w3Xo904hLHA9uzBPdAAjT7gORf_leLEm6bdYsGSINKHssh3XTYl3opqeUXBfhO7iQNYKBBeu3PFgc_tOCgUQMMpXq5XakBh89RqjoAtm2nyMFz9vUkRja0gUSibNXt5lGTzqRsOR200VbVuLOak-Uo1uXNxnl_heFouHXW3wan48ith7ol7ORKZXZln6MKeTE-LdRQZz_7D8",
            cardOpacity: 0.85,
            category: "Literary Fiction",
            synopsis: "An intimate portrait of a medieval scriptorium.",
            lastSessionAgo: "3d ago",
            totalSecondsRead: 1440,
            lastSessionSeconds: 1440,
            totalPages: 290
        )
    ]
}
