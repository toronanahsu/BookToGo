import SwiftUI

// MARK: - Notes Library
struct NotesLibraryView: View {
    @EnvironmentObject private var store: NotesStore
    @Environment(\.dismiss)  private var dismiss

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                ForEach(store.notes) { note in
                    NoteCardView(note: note)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Color.appSurface.ignoresSafeArea())
        .safeAreaInset(edge: .top)    { headerBar    }
        .safeAreaInset(edge: .bottom) { bottomNavBar }
    }

    // MARK: Header
    private var headerBar: some View {
        HStack {
            Color.clear.frame(width: 36, height: 36)
            Spacer()
            Text("Notes")
                .font(.appDisplay())
                .fontWeight(.bold)
                .tracking(1.5)
                .foregroundStyle(Color.appPrimary)
            Spacer()
            // placeholder to balance layout
            Color.clear.frame(width: 36, height: 36)
        }
        .padding(.horizontal, 24)
        .frame(height: 60)
        .background(
            Color.appSurface
                .opacity(0.92)
                .background(.regularMaterial)
        )
    }

    // MARK: Bottom Nav  (Notes tab is active)
    private var bottomNavBar: some View {
        HStack {
            navTab(icon: "books.vertical", label: "Library", isActive: false) { dismiss() }
            Spacer()
            navTab(icon: "plus", label: "Add", isActive: false) {}
            Spacer()
            navTab(icon: "doc.text.fill", label: "Notes", isActive: true) {}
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

// MARK: - Note Card
struct NoteCardView: View {
    let note: Note

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            // Left accent border
            Rectangle()
                .fill(Color.appPrimary)
                .frame(width: 3)

            // Content
            VStack(alignment: .leading, spacing: 0) {
                // Date + book title
                VStack(alignment: .leading, spacing: 3) {
                    Text(note.formattedDate)
                        .font(.appLabelSm())
                        .fontWeight(.semibold)
                        .tracking(0.5)
                        .foregroundStyle(Color.appOnSurfaceVariant)

                    Text(note.bookTitle)
                        .font(.appLabelSm())
                        .fontWeight(.medium)
                        .tracking(0.5)
                        .foregroundStyle(Color.appPrimaryFixed)
                }
                .padding(.bottom, 16)

                // Note content
                Text(note.displayContent)
                    .font(note.isQuote ? .appTitleLg().italic() : .appTitleLg())
                    .fontWeight(.medium)
                    .foregroundStyle(Color.appOnSurface)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
        }
        .frame(minHeight: 160, alignment: .top)
        .background(Color.appSurfaceContainerLowest)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.03), radius: 12, x: 0, y: 3)
    }
}

#Preview {
    NotesLibraryView()
        .environmentObject(NotesStore())
}
