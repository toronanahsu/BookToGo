import SwiftUI
import AVFoundation
import Combine

// MARK: - Barcode Scanner View (Obsidian Dark)
struct BarcodeScannerView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var booksStore: BooksStore
    @StateObject private var scanner = BarcodeScannerController()
    @State private var scanLineOffset: CGFloat = -90
    @State private var isScanning = true
    @State private var foundVolume: BookVolume?
    @State private var isLookingUp = false
    @State private var lookupError: String?

    private let frameW: CGFloat = 260
    private let frameH: CGFloat = 156   // ~0.6 ratio for barcode

    var body: some View {
        ZStack {
            // Camera layer
            CameraPreviewLayer(session: scanner.session)
                .ignoresSafeArea()

            // Dark overlay with transparent cutout
            ScannerOverlayShape(frameW: frameW, frameH: frameH)
                .ignoresSafeArea()

            // Scan line (inside the cutout area)
            if isScanning {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [.clear, .white.opacity(0.75), .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: frameW - 16, height: 2)
                    .shadow(color: .white.opacity(0.5), radius: 6)
                    .offset(y: scanLineOffset)
                    .allowsHitTesting(false)
            }

            // UI chrome
            VStack {
                topBar
                Spacer()
                bottomBar
            }
        }
        .onAppear {
            scanner.startSession()
            animateScanLine()
        }
        .onDisappear {
            scanner.stopSession()
        }
        .onChange(of: scanner.scannedCode) { _, code in
            guard let isbn = code else { return }
            isScanning = false
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            isLookingUp = true
            Task {
                do {
                    let volumes = try await BookSearchService.shared.fetchByISBN(isbn)
                    if let first = volumes.first {
                        foundVolume = first
                    } else {
                        lookupError = "No book found for ISBN \(isbn)"
                    }
                } catch {
                    lookupError = error.localizedDescription
                }
                isLookingUp = false
            }
        }
        .sheet(item: $foundVolume) { volume in
            BookSearchResultView(volume: volume)
                .environmentObject(booksStore)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
        .alert("Book Not Found", isPresented: .init(
            get: { lookupError != nil },
            set: { if !$0 { lookupError = nil } }
        )) {
            Button("Scan Again", role: .cancel) {
                scanner.resetScan()
                isScanning = true
                animateScanLine()
            }
        } message: {
            Text(lookupError ?? "")
        }
    }

    // MARK: Top Bar
    private var topBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(.white.opacity(0.15))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)

            Spacer()

            Text("SCAN BARCODE")
                .font(.appTitleSm())
                .tracking(2)
                .foregroundStyle(.white)

            Spacer()

            Button { scanner.toggleTorch() } label: {
                Image(systemName: scanner.torchOn ? "bolt.fill" : "bolt.slash")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(.white.opacity(0.15))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
    }

    // MARK: Bottom Bar
    private var bottomBar: some View {
        VStack(spacing: 8) {
            Text(isLookingUp ? "Looking up book…" : isScanning ? "Position barcode within frame" : "Processing...")
                .font(.appBody())
                .foregroundStyle(.white.opacity(0.85))

            Text(isLookingUp ? "Searching database…" : isScanning ? "Scanning Archive..." : "Found a match!")
                .font(.appLabelMd())
                .foregroundStyle(.white.opacity(0.5))

            Button { } label: {
                Text("Enter ISBN manually")
                    .font(.appLabelMd())
                    .foregroundStyle(.white.opacity(0.65))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .overlay(Capsule().stroke(.white.opacity(0.2), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
        }
        .padding(.bottom, 52)
    }

    // MARK: Animation
    private func animateScanLine() {
        scanLineOffset = -70
        withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
            scanLineOffset = 70
        }
    }
}

// MARK: - Overlay: dark bg with rounded-rect cutout + corner markers
struct ScannerOverlayShape: View {
    let frameW: CGFloat
    let frameH: CGFloat

    var body: some View {
        GeometryReader { geo in
            let cx = geo.size.width / 2
            let cy = geo.size.height / 2
            let rect = CGRect(
                x: cx - frameW / 2,
                y: cy - frameH / 2,
                width: frameW,
                height: frameH
            )

            // Dark vignette with cutout
            ZStack {
                Color.black.opacity(0.62)
                RoundedRectangle(cornerRadius: 10)
                    .frame(width: rect.width, height: rect.height)
                    .blendMode(.destinationOut)
                    .position(x: rect.midX, y: rect.midY)
            }
            .compositingGroup()

            // Corner markers
            let arm: CGFloat = 20
            let thick: CGFloat = 3
            let corners: [(CGFloat, CGFloat, Bool, Bool)] = [
                (rect.minX, rect.minY, false, false),
                (rect.maxX, rect.minY, true,  false),
                (rect.minX, rect.maxY, false, true),
                (rect.maxX, rect.maxY, true,  true),
            ]
            ForEach(0..<4, id: \.self) { i in
                let (x, y, flipH, flipV) = corners[i]
                ZStack {
                    Rectangle().fill(Color.white)
                        .frame(width: arm, height: thick)
                        .offset(x: flipH ? -arm/2 : arm/2)
                    Rectangle().fill(Color.white)
                        .frame(width: thick, height: arm)
                        .offset(y: flipV ? -arm/2 : arm/2)
                }
                .position(x: x, y: y)
            }
        }
    }
}

// MARK: - Camera Preview
struct CameraPreviewLayer: UIViewRepresentable {
    let session: AVCaptureSession
    func makeUIView(context: Context) -> _CameraUIView { _CameraUIView(session: session) }
    func updateUIView(_ uiView: _CameraUIView, context: Context) {}
}

class _CameraUIView: UIView {
    private var previewLayer: AVCaptureVideoPreviewLayer?
    init(session: AVCaptureSession) {
        super.init(frame: .zero)
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        self.layer.addSublayer(layer)
        previewLayer = layer
    }
    required init?(coder: NSCoder) { fatalError() }
    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer?.frame = bounds
    }
}

// MARK: - Scanner Controller
@MainActor
final class BarcodeScannerController: NSObject, ObservableObject {
    @Published var scannedCode: String? = nil
    @Published var torchOn = false

    let session = AVCaptureSession()
    private var captureDevice: AVCaptureDevice?

    override init() {
        super.init()
        configure()
    }

    private func configure() {
        session.beginConfiguration()
        guard
            let device = AVCaptureDevice.default(for: .video),
            let input  = try? AVCaptureDeviceInput(device: device),
            session.canAddInput(input)
        else { session.commitConfiguration(); return }

        captureDevice = device
        session.addInput(input)

        let output = AVCaptureMetadataOutput()
        guard session.canAddOutput(output) else { session.commitConfiguration(); return }
        session.addOutput(output)
        output.setMetadataObjectsDelegate(self, queue: .main)
        output.metadataObjectTypes = [.ean13, .ean8, .code128, .qr]
        session.commitConfiguration()
    }

    func startSession() {
        guard !session.isRunning else { return }
        Task.detached { [weak self] in self?.session.startRunning() }
    }

    func stopSession() {
        guard session.isRunning else { return }
        Task.detached { [weak self] in self?.session.stopRunning() }
    }

    func resetScan() { scannedCode = nil }

    func toggleTorch() {
        guard let d = captureDevice, d.hasTorch else { return }
        try? d.lockForConfiguration()
        torchOn.toggle()
        d.torchMode = torchOn ? .on : .off
        d.unlockForConfiguration()
    }
}

extension BarcodeScannerController: AVCaptureMetadataOutputObjectsDelegate {
    nonisolated func metadataOutput(
        _ output: AVCaptureMetadataOutput,
        didOutput objects: [AVMetadataObject],
        from connection: AVCaptureConnection
    ) {
        guard let obj = objects.first as? AVMetadataMachineReadableCodeObject,
              let code = obj.stringValue else { return }
        Task { @MainActor in self.scannedCode = code }
    }
}

#Preview {
    BarcodeScannerView()
        .environmentObject(BooksStore())
}
