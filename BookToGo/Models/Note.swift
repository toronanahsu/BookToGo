import Foundation

struct Note: Identifiable {
    let id = UUID()
    let bookTitle: String
    let date: Date
    let quote: String
    let thoughts: String
    let page: String
    let chapter: String

    var isQuote: Bool {
        !quote.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var displayContent: String {
        isQuote
            ? "\u{201C}\(quote.trimmingCharacters(in: .whitespaces))\u{201D}"
            : thoughts
    }

    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMMM d, yyyy"
        f.locale = Locale(identifier: "en_US")
        return f
    }()

    var formattedDate: String {
        Note.formatter.string(from: date).uppercased()
    }
}

// MARK: - Sample Data
extension Note {
    static let samples: [Note] = [
        Note(bookTitle: "The Seven Moons of Maali Almeida",
             date: date(2023, 10, 24),
             quote: "The dead are only what the living make of them. We are memories, we are warnings, we are regrets.",
             thoughts: "", page: "", chapter: ""),
        Note(bookTitle: "Brave New World",
             date: date(2023, 10, 21),
             quote: "",
             thoughts: "Analysis of the concept of 'Soma' as a metaphor for modern digital escapism and the erosion of genuine human suffering.",
             page: "", chapter: ""),
        Note(bookTitle: "Meditations",
             date: date(2023, 10, 15),
             quote: "The happiness of your life depends upon the quality of your thoughts.",
             thoughts: "", page: "", chapter: ""),
        Note(bookTitle: "The Unbearable Lightness of Being",
             date: date(2023, 10, 12),
             quote: "",
             thoughts: "Reflections on 'Es Muss Sein'. The weight of decisions versus the lightness of a life lived only once.",
             page: "", chapter: ""),
        Note(bookTitle: "Norwegian Wood",
             date: date(2023, 9, 28),
             quote: "Whiskey, like a beautiful woman, demands appreciation. You gaze first, then it's time to drink.",
             thoughts: "", page: "", chapter: ""),
        Note(bookTitle: "The Prophet",
             date: date(2023, 9, 22),
             quote: "",
             thoughts: "The chapter on 'Work' — the idea that work is love made visible. How does this apply to creative block?",
             page: "", chapter: ""),
    ]

    private static func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: y, month: m, day: d)) ?? Date()
    }
}
