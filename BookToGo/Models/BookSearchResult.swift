import Foundation

// MARK: - Google Books API Response

struct BookSearchResponse: Decodable {
    let items: [BookVolume]?
}

struct BookVolume: Decodable, Identifiable, Hashable {
    let id: String
    let volumeInfo: VolumeInfo
}

struct VolumeInfo: Decodable, Hashable {
    let title: String
    let authors: [String]?
    let description: String?
    let categories: [String]?
    let pageCount: Int?
    let publishedDate: String?
    let imageLinks: ImageLinks?
    let industryIdentifiers: [IndustryIdentifier]?

    var primaryAuthor: String  { authors?.first ?? "Unknown Author" }
    var primaryCategory: String { categories?.first ?? "" }

    var isbn: String? {
        industryIdentifiers?.first { $0.type == "ISBN_13" }?.identifier
            ?? industryIdentifiers?.first { $0.type == "ISBN_10" }?.identifier
    }

    // Google Books serves http:// thumbnails — convert to https:// for ATS
    var coverURL: String? {
        imageLinks?.thumbnail?
            .replacingOccurrences(of: "http://", with: "https://")
    }

    var year: String? {
        guard let d = publishedDate, d.count >= 4 else { return nil }
        return String(d.prefix(4))
    }

    var cleanDescription: String? {
        description?.strippingHTML
    }
}

struct ImageLinks: Decodable, Hashable {
    let thumbnail: String?
    let smallThumbnail: String?
}

struct IndustryIdentifier: Decodable, Hashable {
    let type: String
    let identifier: String
}

// MARK: - HTML Stripping
private extension String {
    var strippingHTML: String {
        replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "&amp;",  with: "&")
            .replacingOccurrences(of: "&lt;",   with: "<")
            .replacingOccurrences(of: "&gt;",   with: ">")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
