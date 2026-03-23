import SwiftUI

private let quoteGold = Color(hex: "#F3D06F")

// MARK: - Note Input Modal
struct NoteInputView: View {
    let book: Book
    @EnvironmentObject private var store: NotesStore
    @Environment(\.dismiss) private var dismiss

    @State private var quote    = ""
    @State private var thoughts = ""
    @State private var page     = ""
    @State private var chapter  = ""

    @FocusState private var focusedField: Field?
    private enum Field { case quote, thoughts, page, chapter }

    private var hasContent: Bool {
        !quote.trimmingCharacters(in: .whitespaces).isEmpty ||
        !thoughts.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider().overlay(Color.appOutlineVariant.opacity(0.4))

            ScrollView {
                VStack(spacing: 0) {
                    quoteRow
                    rowDivider
                    inputRow(icon: "text.alignleft",  placeholder: "Add your thoughts...", text: $thoughts, field: .thoughts)
                    rowDivider
                    inputRow(icon: "bookmark",        placeholder: "Page number",          text: $page,     field: .page)
                    rowDivider
                    inputRow(icon: "list.number",     placeholder: "Chapter",              text: $chapter,  field: .chapter)
                    rowDivider
                    inputRow(icon: "photo",           placeholder: "Image",                text: .constant(""), field: nil)
                }
            }

            Spacer(minLength: 0)
        }
        .background(Color.white)
        .presentationDetents([.large])
        .presentationCornerRadius(40)
        .presentationDragIndicator(.hidden)
        .onAppear { focusedField = .quote }
    }

    // MARK: Header
    private var header: some View {
        HStack {
            Button("Cancel") { dismiss() }
                .font(.appTitleSm())
                .fontWeight(.semibold)
                .foregroundStyle(Color.appOnSurface)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .overlay(Capsule().stroke(Color.appSurfaceContainerHigh, lineWidth: 1))
                .buttonStyle(.plain)

            Spacer()

            Text("Add note")
                .font(.appHeadline())
                .fontWeight(.bold)
                .foregroundStyle(Color.appOnSurface)

            Spacer()

            Button("Save") { saveNote() }
                .font(.appTitleSm())
                .fontWeight(.semibold)
                .foregroundStyle(hasContent ? Color.appOnSurface : Color.appOutlineVariant)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.appSurfaceContainerLowest)
                .clipShape(Capsule())
                .buttonStyle(.plain)
                .disabled(!hasContent)
                .animation(.easeInOut(duration: 0.15), value: hasContent)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
    }

    // MARK: Quote Row (special — multi-line + gold icon)
    private var quoteRow: some View {
        HStack(alignment: .top, spacing: 16) {
            Text("\u{201C}")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(quoteGold)
                .padding(.top, 2)

            TextField("Add a quote...", text: $quote, axis: .vertical)
                .font(.system(size: 20, weight: .light))
                .foregroundStyle(Color.appOnSurface)
                .lineLimit(3...8)
                .focused($focusedField, equals: .quote)
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 40)
    }

    // MARK: Generic Input Row
    private func inputRow(icon: String, placeholder: String, text: Binding<String>, field: Field?) -> some View {
        HStack(spacing: 24) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .regular))
                .foregroundStyle(Color.appOutline)
                .frame(width: 24)

            TextField(placeholder, text: text)
                .font(.appTitleLg())
                .foregroundStyle(Color.appOnSurface)
                .focused($focusedField, equals: field)
                .disabled(field == nil)
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 24)
    }

    private var rowDivider: some View {
        Divider()
            .overlay(Color.appSurfaceContainerLow)
            .padding(.leading, 80)
    }

    // MARK: Save
    private func saveNote() {
        let note = Note(
            bookTitle: book.title,
            date: Date(),
            quote:    quote.trimmingCharacters(in: .whitespaces),
            thoughts: thoughts.trimmingCharacters(in: .whitespaces),
            page:     page.trimmingCharacters(in: .whitespaces),
            chapter:  chapter.trimmingCharacters(in: .whitespaces)
        )
        store.add(note)
        dismiss()
    }
}

#Preview {
    Color.black
        .sheet(isPresented: .constant(true)) {
            NoteInputView(book: Book(
                title: "The Psychology of Money",
                author: "Morgan Housel",
                year: 2021,
                status: .reading,
                progress: 0.64,
                coverURL: ""
            ))
            .environmentObject(NotesStore())
        }
}
