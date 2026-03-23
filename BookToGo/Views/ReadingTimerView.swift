import SwiftUI
import Combine

// MARK: - Immersive Reading Timer
struct ReadingTimerView: View {
    let book: Book
    @Environment(\.dismiss)  private var dismiss
    @EnvironmentObject private var booksStore: BooksStore

    @State private var elapsed: TimeInterval = 0
    @State private var isRunning = true
    @State private var showNoteInput = false
    @State private var sessionSaved = false

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private func saveSession() {
        guard !sessionSaved, elapsed >= 1 else { return }
        sessionSaved = true
        booksStore.addSession(bookId: book.id, seconds: Int(elapsed))
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                background

                // Centerpiece
                VStack(spacing: 0) {
                    Text(formattedTime)
                        .font(.system(size: geo.size.width * 0.13, weight: .ultraLight))
                        .tracking(geo.size.width * 0.008)
                        .foregroundStyle(Color.white)
                        .monospacedDigit()
                        .contentTransition(.numericText())
                        .animation(.linear(duration: 0.2), value: formattedTime)

                    Text(book.title.uppercased())
                        .font(.system(size: 11, weight: .bold))
                        .tracking(6)
                        .foregroundStyle(Color.white.opacity(0.40))
                        .padding(.top, 20)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }

                // Corner controls
                cornerControls
                    .ignoresSafeArea()
            }
        }
        .ignoresSafeArea()
        .background(Color.black)
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .onReceive(ticker) { _ in
            if isRunning { elapsed += 1 }
        }
        .onDisappear { saveSession() }
        .sheet(isPresented: $showNoteInput) {
            NoteInputView(book: book)
        }
    }

    // MARK: Background
    private var background: some View {
        LinearGradient(
            stops: [
                .init(color: Color(hex: "#05070a"), location: 0.0),
                .init(color: Color(hex: "#020408"), location: 0.5),
                .init(color: Color(hex: "#000000"), location: 1.0),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }

    // MARK: Corner Controls
    private var cornerControls: some View {
        VStack {
            HStack {
                dimButton(systemImage: "xmark") { saveSession(); dismiss() }
                Spacer()
            }
            Spacer()
            HStack {
                dimButton(systemImage: isRunning ? "pause" : "play") {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isRunning.toggle()
                    }
                }
                Spacer()
                dimButton(systemImage: "square.and.pencil") { showNoteInput = true }
            }
        }
        .padding(.horizontal, 32)
        .padding(.top, 40)
        .padding(.bottom, 48)
    }

    private func dimButton(systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 22, weight: .light))
                .foregroundStyle(Color.white.opacity(0.70))
                .frame(width: 48, height: 48)
        }
        .buttonStyle(.plain)
    }

    // MARK: Formatted Time
    private var formattedTime: String {
        let total = Int(elapsed)
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }
}

#Preview {
    ReadingTimerView(book: Book(
        title: "The Psychology of Money",
        author: "Morgan Housel",
        year: 2021,
        status: .reading,
        progress: 0.64,
        coverURL: ""
    ))
}
