import SwiftUI

private let timerAccent = Color(hex: "#C8724A")  // warm terracotta CTA

// MARK: - Book Detail View
struct BookDetailView: View {
    let book: Book
    @Environment(\.dismiss)  private var dismiss
    @EnvironmentObject private var booksStore: BooksStore
    @EnvironmentObject private var notesStore: NotesStore
    @State private var showAddMenu   = false
    @State private var showTimer     = false
    @State private var showNotes     = false
    @State private var showNoteInput = false
    @State private var coverRotation: Double = -2

    /// Always reflects the latest store state for mutable fields.
    private var current: Book {
        booksStore.books.first { $0.id == book.id } ?? book
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                bookCover
                    .padding(.top, 40)
                    .padding(.bottom, 40)

                bookMetadata
                    .padding(.bottom, 36)

                actionSection
                    .padding(.horizontal, 24)

                folioSection
                    .padding(.top, 56)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
            }
        }
        .background(Color.appSurface.ignoresSafeArea())
        .safeAreaInset(edge: .top)    { headerBar    }
        .safeAreaInset(edge: .bottom) { bottomNavBar }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.1)) {
                coverRotation = -2
            }
        }
        .sheet(isPresented: $showAddMenu) {
            AddBookMenuView(isPresented: $showAddMenu)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(24)
        }
        .fullScreenCover(isPresented: $showTimer) {
            ReadingTimerView(book: book)
                .environmentObject(booksStore)
        }
        .sheet(isPresented: $showNoteInput) {
            NoteInputView(book: book)
                .environmentObject(notesStore)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
        .navigationDestination(isPresented: $showNotes) {
            NotesLibraryView()
                .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Header Bar
    private var headerBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.appOnSurface)
                    .frame(width: 36, height: 36)
                    .background(Color.appSurfaceContainerHigh)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)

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
        .padding(.horizontal, 20)
        .frame(height: 60)
        .background(
            Color.appSurface
                .opacity(0.92)
                .background(.regularMaterial)
        )
    }

    // MARK: Book Cover
    private var bookCover: some View {
        AsyncImage(url: URL(string: book.coverURL)) { phase in
            switch phase {
            case .success(let image):
                image.resizable().scaledToFill()
            default:
                Color.appSurfaceContainerHigh
            }
        }
        .frame(width: 256, height: 384)
        .clipped()
        .overlay(spineOverlay)
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: 0,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 8,
                topTrailingRadius: 8
            )
        )
        .shadow(color: .black.opacity(0.10), radius: 60, x: 20, y: 20)
        .shadow(color: .black.opacity(0.05), radius: 15, x: -5, y: 0)
        .rotationEffect(.degrees(coverRotation))
    }

    private var spineOverlay: some View {
        ZStack(alignment: .leading) {
            LinearGradient(
                stops: [
                    .init(color: .black.opacity(0.10), location: 0.00),
                    .init(color: .clear,               location: 0.05),
                    .init(color: .clear,               location: 0.95),
                    .init(color: .black.opacity(0.10), location: 1.00),
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
            Rectangle()
                .fill(.black.opacity(0.10))
                .frame(width: 4)
        }
    }

    // MARK: Book Metadata
    private var bookMetadata: some View {
        VStack(spacing: 4) {
            Text("Currently Reading")
                .font(.appLabelSm())
                .fontWeight(.semibold)
                .tracking(1)
                .foregroundStyle(Color.appPrimaryFixed)

            Text(book.title)
                .font(.appHeadline())
                .fontWeight(.bold)
                .foregroundStyle(Color.appOnSurface)
                .multilineTextAlignment(.center)
                .padding(.top, 4)

            if let year = book.year {
                Text("\(book.author) · \(year)")
                    .font(.appBody())
                    .foregroundStyle(Color.appOnSurfaceVariant)
            } else {
                Text(book.author)
                    .font(.appBody())
                    .foregroundStyle(Color.appOnSurfaceVariant)
            }
        }
        .padding(.horizontal, 32)
    }

    // MARK: Action Section
    private var actionSection: some View {
        VStack(spacing: 0) {
            // Stats row
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Time Read")
                        .font(.appLabelSm())
                        .tracking(0.5)
                        .foregroundStyle(Color.appPrimaryFixed)
                    Text(current.formattedTotalTime)
                        .font(.appTitleSm())
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.appOnSurface)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Progress")
                        .font(.appLabelSm())
                        .tracking(0.5)
                        .foregroundStyle(Color.appPrimaryFixed)
                    Text("\(Int(current.progress * 100))%")
                        .font(.appTitleSm())
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.appOnSurface)
                }
            }
            .padding(.bottom, 10)

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.appSurfaceContainerHigh)
                        .frame(height: 4)
                    Capsule()
                        .fill(Color.appPrimary)
                        .frame(width: geo.size.width * current.progress, height: 4)
                }
            }
            .frame(height: 4)
            .padding(.bottom, 28)

            if current.status == .finished {
                // Read Again CTA
                Button {
                    booksStore.readAgain(bookId: book.id)
                } label: {
                    Text("Read Again")
                        .font(.appTitleSm())
                        .fontWeight(.bold)
                        .tracking(1.5)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(Color.appPrimary)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
            } else {
                // Start Timer CTA
                Button { showTimer = true } label: {
                    Text("Start Timer")
                        .font(.appTitleSm())
                        .fontWeight(.bold)
                        .tracking(1.5)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(timerAccent)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: timerAccent.opacity(0.30), radius: 20, x: 0, y: 6)
                }
                .buttonStyle(.plain)

                // Mark as Finished
                Button {
                    booksStore.markFinished(bookId: book.id)
                } label: {
                    Text("Mark as Finished")
                        .font(.appLabelMd())
                        .fontWeight(.semibold)
                        .tracking(0.5)
                        .foregroundStyle(Color.appOnSurfaceVariant)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: Folio Section
    private var folioSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Divider()
                .overlay(Color.appOutlineVariant.opacity(0.4))
                .padding(.bottom, 40)

            VStack(alignment: .leading, spacing: 36) {
                if let synopsis = book.synopsis {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(book.title)
                            .font(.appLabelSm())
                            .fontWeight(.semibold)
                            .tracking(1)
                            .foregroundStyle(Color.appPrimaryFixed)
                        Text(synopsis)
                            .font(.appBody())
                            .foregroundStyle(Color.appOnSurfaceVariant)
                            .lineSpacing(6)
                    }
                }

                VStack(spacing: 0) {
                    Divider().overlay(Color.appOutlineVariant.opacity(0.3))
                    metaGrid
                    Divider().overlay(Color.appOutlineVariant.opacity(0.3))
                }
                .padding(.vertical, 32)

                if let bio = book.authorBio {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("About the Author")
                            .font(.appLabelSm())
                            .fontWeight(.semibold)
                            .tracking(1)
                            .foregroundStyle(Color.appPrimaryFixed)
                        Text(bio)
                            .font(.appBody())
                            .italic()
                            .foregroundStyle(Color.appOnSurfaceVariant)
                            .lineSpacing(6)
                    }
                }

                notesSection
            }
        }
    }

    // MARK: Notes Section
    private var notesSection: some View {
        let bookNotes = notesStore.notes.filter { $0.bookTitle == book.title }
        return VStack(alignment: .leading, spacing: 16) {
            Divider().overlay(Color.appOutlineVariant.opacity(0.4))
                .padding(.bottom, 4)

            HStack {
                Text("Notes")
                    .font(.appLabelSm())
                    .fontWeight(.semibold)
                    .tracking(1)
                    .foregroundStyle(Color.appPrimaryFixed)
                Spacer()
                Button { showNoteInput = true } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                            .font(.system(size: 11, weight: .bold))
                        Text("Add Note")
                            .font(.appLabelSm())
                            .fontWeight(.semibold)
                    }
                    .foregroundStyle(Color.appPrimaryFixed)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.appSecondaryContainer)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }

            if bookNotes.isEmpty {
                Text("No notes yet for this book.")
                    .font(.appBody())
                    .foregroundStyle(Color.appOnSurfaceVariant)
                    .padding(.top, 4)
            } else {
                ForEach(bookNotes) { note in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(note.formattedDate)
                            .font(.appLabelSm())
                            .tracking(0.5)
                            .foregroundStyle(Color.appOnSurfaceVariant)
                        Text(note.displayContent)
                            .font(note.isQuote ? .appBody().italic() : .appBody())
                            .foregroundStyle(Color.appOnSurface)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.appSurfaceContainerLowest)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color.appOutlineVariant.opacity(0.4), lineWidth: 1)
                    )
                }
            }
        }
    }

    private var metaGrid: some View {
        VStack(spacing: 28) {
            HStack(alignment: .top, spacing: 0) {
                metaCell(label: "Category", value: book.category ?? "—")
                metaCell(label: "ISBN",     value: book.isbn ?? "—")
            }
            HStack {
                metaCell(label: "Author", value: book.author)
                Spacer()
            }
        }
        .padding(.vertical, 32)
    }

    private func metaCell(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.appLabelSm())
                .fontWeight(.semibold)
                .tracking(1)
                .foregroundStyle(Color.appPrimaryFixed)
            Text(value)
                .font(.appTitleSm())
                .fontWeight(.semibold)
                .foregroundStyle(Color.appOnSurface)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Bottom Nav Bar
    private var bottomNavBar: some View {
        HStack {
            navTab(icon: "books.vertical.fill", label: "Library", isActive: true) { dismiss() }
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

#Preview {
    NavigationStack {
        BookDetailView(book: Book(
            title: "The Psychology of Money",
            author: "Morgan Housel",
            year: 2021,
            status: .reading,
            progress: 0.64,
            coverURL: "https://lh3.googleusercontent.com/aida/ADBb0ujUePXtUjbGDzRXK5zaDkqtwNqgfbyccBHTLqGruZ_tS7OruNN18Y5BqRyMYC686yusaIz87qBO2PDmhui-pKa06D-B1yvRdid8mKxNnOKv89qgiu_povsZqlUQS7btfgsVKJgzzn1rS5GX-sIrkD3mNQxdz6WvtkczpYhFfcRFBfliFJZonVqk-OZnmjU90LS24jINHFKrCqBOlzCV74_CGuPlOnfD-XI3dvsLFYbq51R3lc2ySCWZAXInqlfVPdXM_MEv3YRBaQ",
            category: "Finance / Psychology",
            isbn: "978-0857197689",
            synopsis: "Timeless lessons on wealth, greed, and happiness.",
            authorBio: "A former columnist at The Wall Street Journal and The Motley Fool, Morgan Housel is a partner at The Collaborative Fund.",
            lastSessionAgo: "42m ago"
        ))
        .toolbar(.hidden, for: .navigationBar)
        .environmentObject(NotesStore())
    }
}
