import SwiftUI

// MARK: - Tab Model
enum LibraryTab: String, CaseIterable {
    case reading  = "Reading"
    case wishlist = "Wishlist"
    case finished = "Finished"
    case onHold   = "On Hold"
}

// MARK: - Home Empty State View
struct HomeEmptyStateView: View {
    @State private var selectedTab: LibraryTab = .reading
    @State private var showAddMenu = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.appSurface.ignoresSafeArea()

            VStack(spacing: 0) {
                headerBar
                tabRow
                emptyStateContent
                    .frame(maxHeight: .infinity)
                // Spacer so content doesn't hide behind bottom nav
                Spacer().frame(height: 80)
            }

            bottomNavBar
        }
        .sheet(isPresented: $showAddMenu) {
            AddBookMenuView(isPresented: $showAddMenu)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(24)
        }
    }

    // MARK: Header Bar
    private var headerBar: some View {
        HStack(alignment: .center) {
            Text("LIBRARY")
                .font(.appDisplay())
                .foregroundStyle(Color.appOnBackground)
                .tracking(2)

            Spacer()

            HStack(spacing: 12) {
                Button { } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundStyle(Color.appOnSurface)
                }
                Button { showAddMenu = true } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundStyle(Color.appOnSurface)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }

    // MARK: Tab Row
    private var tabRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(LibraryTab.allCases, id: \.self) { tab in
                    tabButton(tab)
                }
            }
            .padding(.horizontal, 24)
        }
        .padding(.bottom, 16)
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
                .foregroundStyle(isSelected ? Color.appOnPrimaryContainer : Color.appOnSurfaceVariant)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.appPrimaryContainer : Color.appSurfaceContainerHigh)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: Empty State
    private var emptyStateContent: some View {
        VStack(spacing: 16) {
            Spacer()

            // Stacked books illustration
            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.appSurfaceContainerHigh)
                    .frame(width: 72, height: 96)
                    .offset(x: -12, y: 8)
                    .rotationEffect(.degrees(-6))

                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.appSurfaceContainerHighest)
                    .frame(width: 72, height: 96)
                    .offset(x: 8, y: 4)
                    .rotationEffect(.degrees(4))

                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.appSurfaceContainerLowest)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(Color.appOutlineVariant, lineWidth: 1)
                    )
                    .frame(width: 72, height: 96)

                Image(systemName: "book.closed")
                    .font(.system(size: 28, weight: .light))
                    .foregroundStyle(Color.appOutline)
            }
            .frame(height: 120)

            VStack(spacing: 8) {
                Text("The Library is Open")
                    .font(.appTitleLg())
                    .foregroundStyle(Color.appOnSurface)

                Text("No Books Yet")
                    .font(.appBody())
                    .foregroundStyle(Color.appOnSurfaceVariant)

                Text("Start your collection by tapping the + button\nbelow or in the header.")
                    .font(.appBody())
                    .foregroundStyle(Color.appOutline)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }

            Button { showAddMenu = true } label: {
                Text("Add Your First Book")
                    .font(.appTitleSm())
                    .foregroundStyle(Color.appOnPrimaryContainer)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 14)
                    .background(Color.appPrimaryContainer)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .padding(.top, 8)

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
    }

    // MARK: Bottom Nav Bar
    private var bottomNavBar: some View {
        HStack(alignment: .center) {
            navItem(icon: "house.fill",  label: "Home",    isActive: true)
            Spacer()
            navItem(icon: "magnifyingglass", label: "Search", isActive: false)
            Spacer()

            // FAB +
            Button { showAddMenu = true } label: {
                ZStack {
                    Circle()
                        .fill(Color.appPrimary)
                        .frame(width: 52, height: 52)
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(Color.appInverseOnSurface)
                }
            }
            .buttonStyle(.plain)

            Spacer()
            navItem(icon: "chart.bar",   label: "Stats",   isActive: false)
            Spacer()
            navItem(icon: "person",      label: "Profile", isActive: false)
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 12)
        .background(
            Color.appSurfaceContainerLowest
                .opacity(0.92)
                .background(.ultraThinMaterial)
        )
        .overlay(
            Rectangle()
                .frame(height: 0.5)
                .foregroundStyle(Color.appOutlineVariant),
            alignment: .top
        )
        .ignoresSafeArea(edges: .bottom)
    }

    private func navItem(icon: String, label: String, isActive: Bool) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: isActive ? .semibold : .regular))
                .foregroundStyle(isActive ? Color.appPrimary : Color.appOutline)
            Text(label)
                .font(.appLabelSm())
                .foregroundStyle(isActive ? Color.appPrimary : Color.appOutline)
        }
    }
}

#Preview {
    HomeEmptyStateView()
}
