import Foundation

enum BookSearchError: LocalizedError {
    case notFound
    case network(Error)

    var errorDescription: String? {
        switch self {
        case .notFound:      return "No books found for this search."
        case .network(let e): return e.localizedDescription
        }
    }
}

final class BookSearchService {
    static let shared = BookSearchService()
    private init() {}

    private let base = "https://www.googleapis.com/books/v1/volumes"

    func search(query: String) async throws -> [BookVolume] {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let url = URL(string: "\(base)?q=\(encoded)&maxResults=20")!
        return try await fetch(url)
    }

    func fetchByISBN(_ isbn: String) async throws -> [BookVolume] {
        let clean = isbn.replacingOccurrences(of: "-", with: "")
        let url = URL(string: "\(base)?q=isbn:\(clean)")!
        return try await fetch(url)
    }

    private func fetch(_ url: URL) async throws -> [BookVolume] {
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let response  = try JSONDecoder().decode(BookSearchResponse.self, from: data)
            guard let items = response.items, !items.isEmpty else {
                throw BookSearchError.notFound
            }
            return items
        } catch let e as BookSearchError { throw e }
          catch { throw BookSearchError.network(error) }
    }
}
