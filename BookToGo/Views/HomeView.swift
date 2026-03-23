import SwiftUI

// MARK: - Home View
struct HomeView: View {
    @EnvironmentObject private var booksStore: BooksStore
    @State private var selectedTab:   LibraryTab = .reading
    @State private var showAddMenu  = false
    @State private var showNotes    = false
    @State private var showSearch   = false
    @State private var showScanner  = false
    @State private var pendingSearch  = false
    @State private var pendingScanner = false

    private var filteredBooks: [Book] {
        switch selectedTab {
        case .reading:  return booksStore.books.filter { $0.status == .reading  }
        case .wishlist: return booksStore.books.filter { $0.status == .wishlist }
        case .finished: return booksStore.books.filter { $0.status == .finished }
        case .onHold:   return booksStore.books.filter { $0.status == .onHold   }
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                tabRow
                    .padding(.top, 12)
                    .padding(.bottom, 20)

                if filteredBooks.isEmpty {
                    emptyState
                } else {
                    LazyVStack(spacing: 16) {
                        ForEach(filteredBooks) { book in
                            NavigationLink(value: book) {
                                BookCardView(book: book)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 16)
                }
            }
        }
        .navigationDestination(for: Book.self) { book in
            BookDetailView(book: book)
                .toolbar(.hidden, for: .navigationBar)
        }
        .background(Color.appSurface.ignoresSafeArea())
        .safeAreaInset(edge: .top)    { headerBar    }
        .safeAreaInset(edge: .bottom) { bottomNavBar }
        .sheet(isPresented: $showAddMenu, onDismiss: {
            if pendingSearch  { showSearch  = true; pendingSearch  = false }
            if pendingScanner { showScanner = true; pendingScanner = false }
        }) {
            AddBookMenuView(
                isPresented: $showAddMenu,
                onScanISBN:     { pendingScanner = true },
                onSearchOnline: { pendingSearch  = true }
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(24)
        }
        .sheet(isPresented: $showSearch) {
            NavigationStack {
                BookSearchView()
                    .environmentObject(booksStore)
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .presentationCornerRadius(32)
        }
        .fullScreenCover(isPresented: $showScanner) {
            BarcodeScannerView()
                .environmentObject(booksStore)
        }
        .navigationDestination(isPresented: $showNotes) {
            NotesLibraryView()
                .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Header Bar
    private var headerBar: some View {
        HStack {
            Color.clear.frame(width: 36, height: 36)   // balance the plus button
            Spacer()
            Text("Library")
                .font(.appDisplay())
                .fontWeight(.bold)
                .tracking(1.5)
                .foregroundStyle(Color.appPrimary)
            Spacer()
            Button { showAddMenu = true } label: {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.appOnSurface)
                    .frame(width: 36, height: 36)
                    .background(Color.appSurfaceContainerHigh)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .frame(height: 60)
        .background(
            Color.appSurface
                .opacity(0.92)
                .background(.regularMaterial)
        )
    }

    // MARK: Tab Row
    private var tabRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(LibraryTab.allCases, id: \.self) { tab in
                    tabButton(tab)
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private func tabButton(_ tab: LibraryTab) -> some View {
        let isSelected = selectedTab == tab
        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTab = tab
            }
        } label: {
            Text(tab.rawValue)
                .font(.appLabelMd())
                .fontWeight(.semibold)
                .tracking(0.5)
                .foregroundStyle(isSelected ? .white : Color.appOnSurfaceVariant)
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .background(isSelected ? Color.appPrimary : Color.appSurfaceContainerHigh)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: Empty State
    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: selectedTab.emptyIcon)
                .font(.system(size: 36, weight: .light))
                .foregroundStyle(Color.appOutlineVariant)
            Text(selectedTab.emptyMessage)
                .font(.appBody())
                .foregroundStyle(Color.appOnSurfaceVariant)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
        .padding(.horizontal, 40)
    }

    // MARK: Bottom Nav Bar
    private var bottomNavBar: some View {
        HStack {
            navTab(icon: "books.vertical.fill", label: "Library", isActive: true) {}
            Spacer()
            navTab(icon: "plus", label: "Add", isActive: false) { showAddMenu = true }
            Spacer()
            navTab(icon: "doc.text", label: "Notes", isActive: false) { showNotes = true }
        }
        .padding(.horizontal, 40)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background(
            Color.appSurfaceContainerLowest
                .opacity(0.92)
                .background(.ultraThinMaterial)
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(
            Rectangle()
                .frame(height: 0.5)
                .foregroundStyle(Color.appOutlineVariant.opacity(0.5)),
            alignment: .top
        )
    }

    private func navTab(
        icon: String, label: String, isActive: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: isActive ? .semibold : .regular))
                    .foregroundStyle(isActive ? Color.appPrimary : Color.appOnSurfaceVariant)
                Text(label)
                    .font(.appLabelSm())
                    .fontWeight(isActive ? .semibold : .regular)
                    .foregroundStyle(isActive ? Color.appPrimary : Color.appOnSurfaceVariant)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - LibraryTab helpers
extension LibraryTab {
    var emptyIcon: String {
        switch self {
        case .reading:  return "book.closed"
        case .wishlist: return "heart"
        case .finished: return "checkmark.circle"
        case .onHold:   return "pause.circle"
        }
    }
    var emptyMessage: String {
        switch self {
        case .reading:  return "No books in progress.\nTap + to start reading."
        case .wishlist: return "Your wishlist is empty.\nAdd books you want to read next."
        case .finished: return "No finished books yet.\nKeep reading!"
        case .onHold:   return "No paused books.\nBooks you shelve will appear here."
        }
    }
}

// MARK: - Book Card
struct BookCardView: View {
    let book: Book
    @EnvironmentObject private var booksStore: BooksStore
    @State private var showMenu = false

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            coverImage
            infoColumn
        }
        .padding(16)
        .background(Color.appSurfaceContainerLowest)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 16, x: 0, y: 4)
        .opacity(book.cardOpacity)
        .confirmationDialog(book.title, isPresented: $showMenu, titleVisibility: .visible) {
            if book.status != .reading  { Button("Move to Reading")  { booksStore.moveStatus(bookId: book.id, to: .reading)  } }
            if book.status != .wishlist { Button("Move to Wishlist") { booksStore.moveStatus(bookId: book.id, to: .wishlist) } }
            if book.status != .onHold   { Button("Put on Hold")      { booksStore.moveStatus(bookId: book.id, to: .onHold)   } }
            if book.status != .finished { Button("Mark as Finished") { booksStore.markFinished(bookId: book.id)              } }
            Button("Remove from Library", role: .destructive) { booksStore.remove(bookId: book.id) }
            Button("Cancel", role: .cancel) {}
        }
    }

    // MARK: Cover
    private var coverImage: some View {
        AsyncImage(url: URL(string: book.coverURL)) { phase in
            switch phase {
            case .success(let image):
                image.resizable().scaledToFill()
            default:
                Color.appSurfaceContainerHigh
                    .overlay(
                        Image(systemName: "book.closed")
                            .font(.system(size: 20, weight: .light))
                            .foregroundStyle(Color.appOutlineVariant)
                    )
            }
        }
        .frame(width: 96, height: 140)
        .clipped()
        .saturation(book.status == .onHold ? 0 : 0)   // keep mono style
        .contrast(book.status == .reading ? 1.2 : 1.0)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .shadow(color: .black.opacity(0.08), radius: 10, x: 4, y: 4)
    }

    // MARK: Info Column
    private var infoColumn: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    statusBadge
                    Text(book.title)
                        .font(.appTitleLg())
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.appOnSurface)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(book.author)
                        .font(.appLabelMd())
                        .foregroundStyle(Color.appOnSurfaceVariant)
                }
                Spacer(minLength: 4)
                moreButton
            }
            Spacer(minLength: 12)
            statusBottomSection
        }
        .frame(minHeight: 108, maxHeight: 140)
    }

    // MARK: Status Badge
    private var statusBadge: some View {
        Text(book.status.label)
            .font(.appLabelSm())
            .fontWeight(.semibold)
            .tracking(0.5)
            .foregroundStyle(badgeForeground)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(badgeBackground)
            .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    private var badgeForeground: Color {
        switch book.status {
        case .reading:  return Color.appOnSecondaryContainer
        case .wishlist: return Color.appPrimaryFixed
        case .finished: return Color.appOnPrimaryContainer
        case .onHold:   return Color.appOnSurfaceVariant
        }
    }

    private var badgeBackground: Color {
        switch book.status {
        case .reading:  return Color.appSecondaryContainer
        case .wishlist: return Color.appSurfaceContainerHigh
        case .finished: return Color.appPrimaryFixed
        case .onHold:   return Color.appSurfaceContainerHighest
        }
    }

    // MARK: More Button
    private var moreButton: some View {
        Button { showMenu = true } label: {
            Image(systemName: "ellipsis")
                .rotationEffect(.degrees(90))
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(Color.appOutline)
                .frame(width: 28, height: 28)
        }
        .buttonStyle(.plain)
    }

    // MARK: Status-specific bottom section
    @ViewBuilder
    private var statusBottomSection: some View {
        switch book.status {
        case .reading:
            progressBar(tint: Color.appPrimary)
        case .wishlist:
            wishlistBottom
        case .finished:
            finishedBottom
        case .onHold:
            onHoldBottom
        }
    }

    // Reading — full progress bar
    private func progressBar(tint: Color) -> some View {
        VStack(spacing: 6) {
            HStack {
                Text("Progress")
                    .font(.appLabelSm())
                    .fontWeight(.semibold)
                    .tracking(0.5)
                    .foregroundStyle(tint)
                Spacer()
                Text("\(Int(book.progress * 100))%")
                    .font(.appLabelMd())
                    .fontWeight(.semibold)
                    .foregroundStyle(tint)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.appSurfaceContainerHighest).frame(height: 5)
                    Capsule().fill(tint).frame(width: geo.size.width * book.progress, height: 5)
                }
            }
            .frame(height: 5)
        }
    }

    // Wishlist — category + year tags
    private var wishlistBottom: some View {
        HStack(spacing: 6) {
            if let cat = book.category {
                Text(cat)
                    .font(.appLabelSm())
                    .foregroundStyle(Color.appOnSurfaceVariant)
                    .lineLimit(1)
            }
            if let year = book.year {
                Text("·")
                    .foregroundStyle(Color.appOutlineVariant)
                Text(String(year))
                    .font(.appLabelSm())
                    .foregroundStyle(Color.appOutlineVariant)
            }
            Spacer()
        }
    }

    // Finished — checkmark + completion date
    private var finishedBottom: some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 13))
                .foregroundStyle(Color.appPrimaryFixed)
            Text(book.formattedFinishedDate ?? "Finished")
                .font(.appLabelSm())
                .fontWeight(.semibold)
                .foregroundStyle(Color.appOnSurfaceVariant)
            Spacer()
        }
    }

    // On Hold — muted progress bar
    private var onHoldBottom: some View {
        VStack(spacing: 6) {
            HStack {
                Text("Paused at")
                    .font(.appLabelSm())
                    .fontWeight(.semibold)
                    .tracking(0.5)
                    .foregroundStyle(Color.appOutline)
                Spacer()
                Text("\(Int(book.progress * 100))%")
                    .font(.appLabelMd())
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.appOutline)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.appSurfaceContainerHighest).frame(height: 5)
                    Capsule()
                        .fill(Color.appOutline.opacity(0.45))
                        .frame(width: geo.size.width * book.progress, height: 5)
                }
            }
            .frame(height: 5)
        }
    }
}

#Preview {
    NavigationStack {
        HomeView()
            .environmentObject(BooksStore())
    }
}
