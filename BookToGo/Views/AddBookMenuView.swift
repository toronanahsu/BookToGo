import SwiftUI

// MARK: - Add Book Menu (Bottom Sheet)
struct AddBookMenuView: View {
    @Binding var isPresented: Bool
    var onScanISBN:     (() -> Void)? = nil
    var onSearchOnline: (() -> Void)? = nil

    var body: some View {
        ZStack {
            Color.appSurfaceContainerLowest.ignoresSafeArea()

            VStack(spacing: 0) {
                // Title
                Text("Add a Book")
                    .font(.appHeadline())
                    .fontWeight(.bold)
                    .foregroundStyle(Color.appOnSurface)
                    .padding(.top, 28)
                    .padding(.bottom, 28)

                // Options
                VStack(spacing: 12) {
                    addOption(
                        icon: "barcode.viewfinder",
                        title: "Scan ISBN Barcode",
                        subtitle: "Point your camera at the book's barcode",
                        action: {
                            onScanISBN?()
                            isPresented = false
                        }
                    )
                    addOption(
                        icon: "magnifyingglass",
                        title: "Search Online",
                        subtitle: "Find by title, author, or ISBN number",
                        action: {
                            onSearchOnline?()
                            isPresented = false
                        }
                    )
                    addOption(
                        icon: "square.and.pencil",
                        title: "Enter Manually",
                        subtitle: "Type in the book details yourself",
                        action: { isPresented = false }
                    )
                }
                .padding(.horizontal, 24)

                // Cancel
                Button { isPresented = false } label: {
                    Text("Cancel")
                        .font(.appTitleSm())
                        .foregroundStyle(Color.appOnSurfaceVariant)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.appSurfaceContainerHigh)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 36)
            }
        }
    }

    // MARK: Option Row
    private func addOption(
        icon: String,
        title: String,
        subtitle: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.appSurfaceContainerHigh)
                        .frame(width: 48, height: 48)
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .regular))
                        .foregroundStyle(Color.appOnSurface)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.appTitleSm())
                        .foregroundStyle(Color.appOnSurface)
                    Text(subtitle)
                        .font(.appLabelMd())
                        .foregroundStyle(Color.appOnSurfaceVariant)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.appOutlineVariant)
            }
            .padding(16)
            .background(Color.appSurfaceContainerLow)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.appOutlineVariant.opacity(0.15), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    Color.gray
        .sheet(isPresented: .constant(true)) {
            AddBookMenuView(isPresented: .constant(true))
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(24)
                .environmentObject(BooksStore())
        }
}
