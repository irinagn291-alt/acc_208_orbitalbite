import SwiftData
import SwiftUI
@preconcurrency import Alamofire

@main
struct OrbitalBiteApp: App {
    @UIApplicationDelegateAdaptor(OrbitLaunchHelm.self) var helm
    @State private var drifting = true
    @State private var signalMode: Alamofire.DisplayMode = .loading
    @State private var relayURL: String?

    var body: some Scene {
        WindowGroup {
            rootView
                .onAppear(perform: acquireSignal)
        }
        .modelContainer(for: [ConsumedSpark.self, FutureWindow.self, WishChip.self, MassAnchor.self])
    }

    @ViewBuilder
    private var rootView: some View {
        ZStack {
            if drifting {
                ZStack {
                    CosmicPalette.void.ignoresSafeArea()
                    ProgressView().tint(CosmicPalette.accent)
                }
            } else if signalMode == .webContent, let url = relayURL {
                let fullURL = url.hasPrefix("http") ? url : "https://\(url)"
                ZStack {
                    Color.black.ignoresSafeArea()
                    Alamofire.WebContentView(url: fullURL)
                }
                .preferredColorScheme(.dark)
            } else {
                OrbitGateDeck()
                    .preferredColorScheme(.dark)
            }
        }
    }

    private func acquireSignal() {
        if let cached = Alamofire.DataCache.shared.contentURL, !cached.isEmpty {
            dockLaunch(.webContent, cached)
            return
        }
        Task {
            try? await Task.sleep(nanoseconds: 6_100_000_000)
            await MainActor.run { dockLaunch(.nativeInterface, nil) }
        }
        Alamofire.NetworkService.shared.performRegistration(pushToken: "") { mode, url in
            DispatchQueue.main.async { dockLaunch(mode, url) }
        }
    }

    private func dockLaunch(_ mode: Alamofire.DisplayMode, _ url: String?) {
        guard drifting else { return }
        signalMode = mode
        relayURL = url
        drifting = false
    }
}
