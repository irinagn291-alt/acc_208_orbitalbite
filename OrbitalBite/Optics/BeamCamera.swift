import SwiftUI
import VisionKit

@MainActor
enum BeamOptics {
    static var live: Bool {
        DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }
}

enum BeamBeacons {
    static let locked: [(code: String, name: String)] = [
        ("7622210449283", "Prince"),
        ("8000500037560", "Bueno"),
        ("3046920029759", "Lindt")
    ]
}

struct BeamLens: UIViewControllerRepresentable {
    var onLock: (String) -> Void

    func makeCoordinator() -> Helm { Helm(onLock: onLock) }

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let vc = DataScannerViewController(
            recognizedDataTypes: [.barcode(symbologies: [.ean13, .ean8, .upce, .qr])],
            qualityLevel: .accurate,
            recognizesMultipleItems: false,
            isHighFrameRateTrackingEnabled: false,
            isHighlightingEnabled: true
        )
        vc.delegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ vc: DataScannerViewController, context: Context) {
        context.coordinator.onLock = onLock
        guard !vc.isScanning else { return }
        DispatchQueue.main.async { try? vc.startScanning() }
    }

    static func dismantleUIViewController(_ vc: DataScannerViewController, coordinator: Helm) {
        vc.stopScanning()
    }

    final class Helm: NSObject, DataScannerViewControllerDelegate {
        var onLock: (String) -> Void
        private var last = ""
        init(onLock: @escaping (String) -> Void) { self.onLock = onLock }

        func dataScanner(_ dataScanner: DataScannerViewController, didTapOn item: RecognizedItem) {
            guard case .barcode(let mark) = item, let payload = mark.payloadStringValue, payload != last else { return }
            last = payload
            onLock(payload)
        }
    }
}

struct BeamReticle: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .stroke(CosmicPalette.accent, lineWidth: 2)
            .padding(36)
            .allowsHitTesting(false)
    }
}
