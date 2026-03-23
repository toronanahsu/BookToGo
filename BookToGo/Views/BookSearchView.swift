import SwiftUI

// MARK: - Book Search View
struct BookSearchView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var booksStore: BooksStore

    @State private var query         = ""
    @State private var results: [BookVolume] = []
    @State private var isLoading     = false
    @State private var errorMessage: String?
    @State private var selectedVolume: BookVolume?

    @FocusState private var searchFocused: Bool

    var body: some View {
        ZStack {
            Color.appSurface.ignoresSafeArea()

            VStack(spacing: 0) {
                searchBar
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    .padding(.bottom, 12)

                Divider().overlay(Color.appOutlineVariant.opacity(0.3))

                Group {
                    if isLoading {
                        loadingView
                    } else if let msg = errorMessage {
                        stateView(icon: "wifi.slash", title: "Something went wrong", subtitle: msg)
                    } else if results.isEmpty && !query.isEmpty {
                        stateView(icon: "magnifyingglass", title: "No results", subtitle: "Try a different title, author, or ISBN")
                    } else {
                        resultsList
                    }
                }
            }
        }
        .navigationTitle("Search")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.appOnSurface)
                }
                .buttonStyle(.plain)
            }
        }
        .toolbarBackground(Color.appSurface, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear { searchFocused = true }
        .sheet(item: $selectedVolume) { volume in
            BookSearchResultView(volume: volume)
                .environmentObject(booksStore)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
    }

    // MARK: Search Bar
    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16))
                .foregroundStyle(Color.appOutline)

            TextField("Title, author, or ISBN…", text: $query)
                .font(.appBody())
                .foregroundStyle(Color.appOnSurface)
                .focused($searchFocused)
                .submitLabel(.search)
                .onSubmit { performSearch() }
                .onChange(of: query) { _, new in
                    if new.isEmpty { results = []; errorMessage = nil }
                }

            if !query.isEmpty {
                Button {
                    query = ""; results = []; errorMessage = nil
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.appOutline)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.appSurfaceContainerHigh)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: Results List
    private var resultsList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(results) { volume in
                    Button { selectedVolume = volume } label: {
                        SearchResultRow(volume: volume)
                            .padding(.horizontal, 24)
                    }
                    .buttonStyle(.plain)

                    if volume.id != results.last?.id {
                        Divider()
                            .padding(.leading, 24 + 52 + 16)
                    }
                }
            }
            .padding(.bottom, 40)
        }
    }

    // MARK: State Views
    private var loadingView: some View {
        VStack(spacing: 12) {
            Spacer()
            ProgressView().tint(Color.appOnSurfaceVariant).scaleEffect(1.1)
            Text("Searching…")
                .font(.appLabelMd())
                .foregroundStyle(Color.appOutline)
            Spacer()
        }
    }

    private func stateView(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 10) {
            Spacer()
            Image(systemName: icon)
                .font(.system(size: 32, weight: .light))
                .foregroundStyle(Color.appOutlineVariant)
            Text(title)
                .font(.appTitleSm())
                .foregroundStyle(Color.appOnSurface)
            Text(subtitle)
                .font(.appBody())
                .foregroundStyle(Color.appOutline)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
        }
    }

    // MARK: Search Action
    private func performSearch() {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        isLoading     = true
        errorMessage  = nil
        results       = []
        searchFocused = false

        Task {
            do {
                results = try await BookSearchService.shared.search(query: trimmed)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}

// MARK: - Search Result Row
struct SearchResultRow: View {
    let volume: BookVolume

    var body: some View {
        HStack(spacing: 16) {
            AsyncImage(url: URL(string: volume.volumeInfo.coverURL ?? "")) { phase in
                switch phase {
                case .success(let img): img.resizable().scaledToFill()
                default:
                    Color.appSurfaceContainerHigh
                        .overlay(Image(systemName: "book.closed")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.appOutline))
                }
            }
            .frame(width: 44, height: 64)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 4))

            VStack(alignment: .leading, spacing: 4) {
                Text(volume.volumeInfo.title)
                    .font(.appTitleSm())
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.appOnSurface)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Text(volume.volumeInfo.primaryAuthor)
                    .font(.appBody())
                    .foregroundStyle(Color.appOnSurfaceVariant)
                    .lineLimit(1)

                if let year = volume.volumeInfo.year {
                    Text(year)
                        .font(.appLabelSm())
                        .foregroundStyle(Color.appOutline)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color.appOutlineVariant)
        }
        .padding(.vertical, 14)
    }
}

#Preview {
    NavigationStack {
        BookSearchView()
            .environmentObject(BooksStore())
    }
}
