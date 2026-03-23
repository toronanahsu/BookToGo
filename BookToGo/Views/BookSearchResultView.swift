import SwiftUI

// MARK: - Book Search Result View
struct BookSearchResultView: View {
    let volume: BookVolume
    @EnvironmentObject private var booksStore: BooksStore
    @Environment(\.dismiss) private var dismiss

    @State private var added = false

    private var info: VolumeInfo { volume.volumeInfo }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                coverSection
                    .padding(.top, 40)
                    .padding(.bottom, 32)

                metadataSection
                    .padding(.horizontal, 28)
                    .padding(.bottom, 32)

                if let desc = info.cleanDescription, !desc.isEmpty {
                    descriptionSection(desc)
                        .padding(.horizontal, 28)
                        .padding(.bottom, 32)
                }

                addButton
                    .padding(.horizontal, 28)
                    .padding(.bottom, 56)
            }
        }
        .safeAreaInset(edge: .top) { sheetHeader }
        .background(Color.appSurface.ignoresSafeArea())
    }

    // MARK: Sheet Header
    private var sheetHeader: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.appOnSurface)
                    .frame(width: 36, height: 36)
                    .background(Color.appSurfaceContainerHigh)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)

            Spacer()

            Text("BOOK FOUND")
                .font(.appLabelSm())
                .fontWeight(.bold)
                .tracking(4)
                .foregroundStyle(Color.appPrimaryFixed)

            Spacer()

            Color.clear.frame(width: 36, height: 36)
        }
        .padding(.horizontal, 24)
        .frame(height: 64)
        .background(
            Color.appSurface
                .opacity(0.92)
                .background(.regularMaterial)
        )
    }

    // MARK: Cover
    private var coverSection: some View {
        AsyncImage(url: URL(string: info.coverURL ?? "")) { phase in
            switch phase {
            case .success(let img):
                img.resizable().scaledToFill()
            default:
                Color.appSurfaceContainerHigh
                    .overlay(
                        Image(systemName: "book.closed")
                            .font(.system(size: 40, weight: .light))
                            .foregroundStyle(Color.appOutline)
                    )
            }
        }
        .frame(width: 160, height: 240)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .shadow(color: .black.opacity(0.12), radius: 24, x: 0, y: 12)
    }

    // MARK: Metadata
    private var metadataSection: some View {
        VStack(spacing: 20) {
            // Title + Author
            VStack(spacing: 6) {
                Text(info.title)
                    .font(.appHeadline())
                    .fontWeight(.bold)
                    .foregroundStyle(Color.appOnSurface)
                    .multilineTextAlignment(.center)

                Text(info.primaryAuthor)
                    .font(.appBody())
                    .foregroundStyle(Color.appOnSurfaceVariant)

                if let year = info.year {
                    Text(year)
                        .font(.appLabelMd())
                        .foregroundStyle(Color.appOutline)
                }
            }

            Divider().overlay(Color.appOutlineVariant.opacity(0.5))

            // Meta grid
            VStack(spacing: 16) {
                HStack(alignment: .top) {
                    metaCell(label: "Category",
                             value: info.primaryCategory.isEmpty ? "—" : info.primaryCategory)
                    metaCell(label: "Pages",
                             value: info.pageCount.map { "\($0)" } ?? "—")
                }
                HStack(alignment: .top) {
                    metaCell(label: "ISBN",      value: info.isbn ?? "—")
                    metaCell(label: "Published", value: info.year ?? "—")
                }
            }
        }
    }

    private func metaCell(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased())
                .font(.appLabelSm())
                .tracking(3)
                .foregroundStyle(Color.appPrimaryFixed)
            Text(value)
                .font(.appTitleSm())
                .fontWeight(.semibold)
                .foregroundStyle(Color.appOnSurface)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Description
    private func descriptionSection(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider().overlay(Color.appOutlineVariant.opacity(0.5))

            Text("ABOUT THIS BOOK")
                .font(.appLabelSm())
                .fontWeight(.bold)
                .tracking(4)
                .foregroundStyle(Color.appPrimaryFixed)
                .padding(.top, 8)

            Text(text)
                .font(.appBody())
                .foregroundStyle(Color.appOnSurfaceVariant)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Add Button
    private var addButton: some View {
        Button {
            addToLibrary()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: added ? "checkmark" : "plus")
                    .font(.system(size: 14, weight: .bold))
                Text(added ? "Added to Library" : "Add to Library")
                    .font(.appTitleSm())
                    .fontWeight(.black)
                    .tracking(2)
            }
            .foregroundStyle(Color.appOnPrimaryContainer)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(added ? Color.appPrimaryFixed : Color.appPrimaryContainer)
            .clipShape(Capsule())
            .animation(.easeInOut(duration: 0.2), value: added)
        }
        .buttonStyle(.plain)
        .disabled(added)
    }

    // MARK: Add to Library
    private func addToLibrary() {
        let book = Book(
            title:       info.title,
            author:      info.primaryAuthor,
            year:        info.year.flatMap { Int($0) },
            status:      .reading,
            progress:    0.0,
            coverURL:    info.coverURL ?? "",
            cardOpacity: 1.0,
            category:    info.primaryCategory.isEmpty ? nil : info.primaryCategory,
            isbn:        info.isbn,
            synopsis:    info.cleanDescription,
            authorBio:   nil,
            lastSessionAgo: nil,
            totalPages:  info.pageCount
        )
        booksStore.add(book)
        added = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { dismiss() }
    }
}

#Preview {
    Color.black.sheet(isPresented: .constant(true)) {
        BookSearchResultView(volume: BookVolume(
            id: "preview",
            volumeInfo: VolumeInfo(
                title: "The Psychology of Money",
                authors: ["Morgan Housel"],
                description: "Timeless lessons on wealth, greed, and happiness.",
                categories: ["Finance"],
                pageCount: 256,
                publishedDate: "2020",
                imageLinks: nil,
                industryIdentifiers: [IndustryIdentifier(type: "ISBN_13", identifier: "978-0857197689")]
            )
        ))
        .environmentObject(BooksStore())
        .presentationDetents([.large])
    }
}
