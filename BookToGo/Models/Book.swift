import Foundation

struct Book: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let author: String
    let year: Int?
    var status: BookStatus
    var progress: Double        // 0.0 – 1.0
    let coverURL: String
    var cardOpacity: Double = 1.0

    // Detail fields
    var category: String?
    var isbn: String?
    var synopsis: String?
    var authorBio: String?
    var lastSessionAgo: String?   // legacy display string for sample data

    // Time & completion tracking
    var totalSecondsRead: Int = 0
    var lastSessionSeconds: Int = 0
    var totalPages: Int?   = nil
    var finishedDate: Date? = nil

    // MARK: - Computed

    /// Estimated total reading seconds based on page count (default 200 pages @ 40 pages/hr)
    var estimatedTotalSeconds: Double {
        let pages = totalPages ?? 200
        return Double(pages) / 40.0 * 3600.0
    }

    /// "3h 12m", "45m", "—"
    var formattedTotalTime: String {
        guard totalSecondsRead > 0 else { return "—" }
        let h = totalSecondsRead / 3600
        let m = (totalSecondsRead % 3600) / 60
        if h > 0 { return m > 0 ? "\(h)h \(m)m" : "\(h)h" }
        if m > 0 { return "\(m)m" }
        return "<1m"
    }

    /// Duration of most recent session, falls back to legacy string
    var formattedLastSession: String {
        if lastSessionSeconds > 0 {
            let h = lastSessionSeconds / 3600
            let m = (lastSessionSeconds % 3600) / 60
            let s = lastSessionSeconds % 60
            if h > 0 { return m > 0 ? "\(h)h \(m)m" : "\(h)h" }
            if m > 0 { return "\(m)m" }
            return "\(s)s"
        }
        return lastSessionAgo ?? "—"
    }

    /// "Mar 22, 2026" – shown on Finished cards
    var formattedFinishedDate: String? {
        guard let date = finishedDate else { return nil }
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f.string(from: date)
    }
}

enum BookStatus {
    case reading, wishlist, finished, onHold

    var label: String {
        switch self {
        case .reading:  return "Reading"
        case .wishlist: return "Wishlist"
        case .finished: return "Finished"
        case .onHold:   return "Paused"
        }
    }

    var isActive: Bool { self == .reading }
}
