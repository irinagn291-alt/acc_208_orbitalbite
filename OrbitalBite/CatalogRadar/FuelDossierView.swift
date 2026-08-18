import SwiftData
import SwiftUI

struct FuelDossierView: View {
    let dossier: FuelDossier
    @Environment(OrbitGate.self) private var gate
    @Environment(\.modelContext) private var ctx
    @Query private var wishes: [WishChip]
    @State private var hero = false

    private var alreadyWished: Bool { wishes.contains { $0.code == dossier.code } }

    var body: some View {
        ZStack {
            CosmicPalette.void.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 20) {
                    FuelThumb(path: dossier.imagePath)
                        .frame(maxWidth: .infinity)
                        .frame(height: 240)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .stroke(CosmicPalette.accent.opacity(0.25), lineWidth: 1)
                        )
                        .shadow(color: CosmicPalette.accent.opacity(0.25), radius: 18)
                        .scaleEffect(hero ? 1 : 0.86)
                        .opacity(hero ? 1 : 0)
                        .padding(.horizontal)

                    VStack(spacing: 6) {
                        Text(dossier.title)
                            .font(.system(.title2, design: .rounded).weight(.bold))
                            .foregroundStyle(CosmicPalette.ink)
                            .multilineTextAlignment(.center)
                        if !dossier.brand.isEmpty {
                            Text(dossier.brand)
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundStyle(CosmicPalette.mute)
                        }
                    }
                    .padding(.horizontal)

                    HStack(spacing: 10) {
                        miniRing("kcal", dossier.kcal100, 250, CosmicPalette.accent)
                        miniRing("P", dossier.protein100, 50, CosmicPalette.protein)
                        miniRing("C", dossier.carbs100, 80, CosmicPalette.carbs)
                        miniRing("F", dossier.fat100, 40, CosmicPalette.fat)
                    }
                    .padding(.horizontal)

                    GlassPane {
                        VStack(alignment: .leading, spacing: 8) {
                            row("Fiber", dossier.fiber100)
                            row("Sugar", dossier.sugar100)
                            row("Salt", dossier.salt100)
                            row("Code", 0, override: dossier.code)
                        }
                    }
                    .padding(.horizontal)

                    VStack(spacing: 10) {
                        CyanPill(title: "Log as burned") { gate.push(.assign(dossier)) }
                        Button("Park on a future window") { gate.push(.assign(dossier)) }
                            .font(.system(.headline, design: .rounded))
                            .foregroundStyle(CosmicPalette.accent)
                        Button(alreadyWished ? "Already in the vault" : "Stash in wish vault") {
                            guard !alreadyWished else { return }
                            ctx.insert(WishChip(from: dossier))
                            gate.pad = .wish
                        }
                        .disabled(alreadyWished)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(CosmicPalette.mute)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 28)
                }
                .padding(.top, 12)
            }
        }
        .navigationTitle("Fuel dossier")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {
            withAnimation(OrbitMotion.ring) { hero = true }
        }
    }

    private func miniRing(_ label: String, _ value: Double, _ cap: Double, _ tint: Color) -> some View {
        VStack(spacing: 6) {
            HaloRing(progress: cap == 0 ? 0 : value / cap, tint: tint)
                .frame(width: 62, height: 62)
            Text(label)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(tint)
            Text(label == "kcal" ? "\(Int(value.rounded()))" : String(format: "%.1fg", value))
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(CosmicPalette.mute)
        }
        .frame(maxWidth: .infinity)
    }

    private func row(_ name: String, _ grams: Double, override: String? = nil) -> some View {
        HStack {
            Text(name).foregroundStyle(CosmicPalette.mute)
            Spacer()
            Text(override ?? String(format: "%.1f g / 100g", grams))
                .font(.system(.subheadline, design: .monospaced))
                .foregroundStyle(CosmicPalette.ink)
        }
    }
}
