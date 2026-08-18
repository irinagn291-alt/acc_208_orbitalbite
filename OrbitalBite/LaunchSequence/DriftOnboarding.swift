import SwiftUI

struct DriftOnboarding: View {
    var finished: () -> Void
    @State private var page = 0

    private let slides: [(art: String, title: String, body: String)] = [
        ("OnboardTrajectory", "Your intake has a trajectory", "Calories become a glowing orbit. Watch today’s burn settle into one halo."),
        ("OnboardLock", "Scan a code. Lock the product.", "Point the lens at a barcode and pull real macros from the open food catalog."),
        ("OnboardBurn", "Log what already burned", "Drop plates into dawn, zenith, dusk, or drift snacks. Telemetry updates instantly."),
        ("OnboardWindows", "Plot future windows", "Park breakfast, lunch, and dinner on upcoming planet-days before they arrive."),
        ("OnboardWish", "Stash a wish. Set apogee.", "Vault foods you want later, then set the calorie mass your orbit should hold.")
    ]

    var body: some View {
        ZStack {
            CosmicPalette.void.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack(spacing: 6) {
                    ForEach(slides.indices, id: \.self) { i in
                        Capsule()
                            .fill(i == page ? CosmicPalette.accent : CosmicPalette.mute.opacity(0.35))
                            .frame(width: i == page ? 22 : 7, height: 7)
                            .animation(OrbitMotion.slam, value: page)
                    }
                }
                .padding(.top, 18)

                TabView(selection: $page) {
                    ForEach(slides.indices, id: \.self) { i in
                        slide(slides[i])
                            .tag(i)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                Button {
                    if page < slides.count - 1 {
                        withAnimation(OrbitMotion.slam) { page += 1 }
                    } else {
                        withAnimation(OrbitMotion.slam) { finished() }
                    }
                } label: {
                    Text(page == slides.count - 1 ? "Enter orbit" : "Next")
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(CosmicPalette.void)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(CosmicPalette.accent, in: Capsule())
                        .contentShape(Capsule())
                        .shadow(color: CosmicPalette.accent.opacity(0.5), radius: 10)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 22)
                .padding(.bottom, 28)
            }
        }
    }

    private func slide(_ item: (art: String, title: String, body: String)) -> some View {
        VStack(spacing: 22) {
            Image(item.art)
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .stroke(CosmicPalette.accent.opacity(0.25), lineWidth: 1)
                )
                .shadow(color: CosmicPalette.accent.opacity(0.28), radius: 24)
                .padding(.horizontal, 28)
                .transition(.scale.combined(with: .opacity))
            Text(item.title)
                .font(.system(.title, design: .rounded).weight(.bold))
                .foregroundStyle(CosmicPalette.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            Text(item.body)
                .font(.system(.body, design: .rounded))
                .foregroundStyle(CosmicPalette.mute)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            Spacer()
        }
        .padding(.top, 24)
    }
}
