import SwiftUI

struct GlassPane<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(16)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(CosmicPalette.accent.opacity(0.22), lineWidth: 1)
            )
    }
}

struct CyanPill: View {
    let title: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(.headline, design: .rounded))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .foregroundStyle(CosmicPalette.void)
                .background(CosmicPalette.accent, in: Capsule())
                .contentShape(Capsule())
                .shadow(color: CosmicPalette.accent.opacity(0.45), radius: 12, y: 4)
        }
        .buttonStyle(.plain)
    }
}

struct GhostSignal: View {
    let art: String
    let headline: String
    let note: String

    var body: some View {
        VStack(spacing: 16) {
            Image(art)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 220)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(CosmicPalette.accent.opacity(0.2), lineWidth: 1)
                )
                .shadow(color: CosmicPalette.accent.opacity(0.25), radius: 18)
            Text(headline)
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(CosmicPalette.ink)
            Text(note)
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(CosmicPalette.mute)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct FuelThumb: View {
    let path: String

    var body: some View {
        CosmicPalette.well
            .overlay { payload }
            .clipped()
    }

    @ViewBuilder
    private var payload: some View {
        if path.hasPrefix("http"), let url = URL(string: path) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let img): img.resizable().scaledToFill()
                default: Image("ProductGhost").resizable().scaledToFill()
                }
            }
        } else if !path.isEmpty {
            Image(path).resizable().scaledToFill()
        } else {
            Image("ProductGhost").resizable().scaledToFill()
        }
    }
}

struct HaloRing: View {
    var progress: Double
    var tint: Color = CosmicPalette.accent

    var body: some View {
        ZStack {
            Circle().stroke(CosmicPalette.ink.opacity(0.08), lineWidth: 16)
            Circle()
                .trim(from: 0, to: min(max(progress, 0.012), 1))
                .stroke(tint, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .shadow(color: tint.opacity(0.85), radius: 14)
            TimelineView(.animation) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                ForEach(0..<3, id: \.self) { i in
                    let a = t * (0.55 + Double(i) * 0.08) + Double(i) * 2.15
                    Circle()
                        .fill(tint)
                        .frame(width: 9, height: 9)
                        .shadow(color: tint, radius: 6)
                        .offset(x: cos(a) * 78, y: sin(a) * 78)
                }
            }
        }
        .animation(OrbitMotion.ring, value: progress)
    }
}
