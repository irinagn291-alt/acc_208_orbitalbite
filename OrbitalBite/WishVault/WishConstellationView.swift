import SwiftData
import SwiftUI

struct WishConstellationView: View {
    @Environment(OrbitGate.self) private var gate
    @Query(sort: \WishChip.stashedAt, order: .reverse) private var chips: [WishChip]
    @State private var bloom = false

    var body: some View {
        ZStack {
            CosmicPalette.void.ignoresSafeArea()
            if chips.isEmpty {
                GhostSignal(
                    art: "EmptyWish",
                    headline: "Vault is dark",
                    note: "Stash a product from its dossier and it will hang here as a chip."
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 18) {
                        ForEach(Array(chips.enumerated()), id: \.element.chipID) { idx, chip in
                            HStack {
                                if idx.isMultiple(of: 2) {
                                    chipNode(chip, idx: idx)
                                    Spacer(minLength: 48)
                                } else {
                                    Spacer(minLength: 48)
                                    chipNode(chip, idx: idx)
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    .padding(.vertical, 16)
                }
            }
        }
        .navigationTitle("Wish vault")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { gate.push(.radar) } label: {
                    Image(systemName: "plus").foregroundStyle(CosmicPalette.accent)
                }
            }
        }
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear { bloom = true }
    }

    private func chipNode(_ chip: WishChip, idx: Int) -> some View {
        Button { gate.push(.wishChip(chip.chipID)) } label: {
            VStack(spacing: 8) {
                FuelThumb(path: chip.imagePath)
                    .frame(width: 96, height: 96)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(CosmicPalette.accent.opacity(0.45), lineWidth: 1.2))
                    .shadow(color: CosmicPalette.accent.opacity(0.25), radius: 10)
                Text(chip.title)
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                    .foregroundStyle(CosmicPalette.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                    .frame(width: 120)
                Text("\(Int(chip.kcal100)) kcal")
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundStyle(CosmicPalette.accent)
            }
            .scaleEffect(bloom ? 1 : 0.4)
            .opacity(bloom ? 1 : 0)
            .animation(OrbitMotion.ring.delay(Double(idx) * 0.06), value: bloom)
        }
        .buttonStyle(.plain)
    }
}

struct WishChipDetailView: View {
    let chipID: UUID
    @Environment(OrbitGate.self) private var gate
    @Environment(\.modelContext) private var ctx
    @Query private var chips: [WishChip]

    private var chip: WishChip? { chips.first { $0.chipID == chipID } }

    var body: some View {
        ZStack {
            CosmicPalette.void.ignoresSafeArea()
            if let chip {
                VStack(spacing: 18) {
                    FuelThumb(path: chip.imagePath)
                        .frame(width: 180, height: 180)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(CosmicPalette.accent, lineWidth: 1.4))
                        .shadow(color: CosmicPalette.accent.opacity(0.4), radius: 16)
                    Text(chip.title)
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .foregroundStyle(CosmicPalette.ink)
                        .multilineTextAlignment(.center)
                    Text(chip.brand).foregroundStyle(CosmicPalette.mute)
                    CyanPill(title: "Assign burn") { gate.push(.assign(chip.asDossier)) }
                    Button("Drop from vault") { ctx.delete(chip) }
                        .foregroundStyle(CosmicPalette.fat)
                    Spacer()
                }
                .padding(22)
            } else {
                GhostSignal(art: "EmptyWish", headline: "Chip gone", note: "This wish already left the vault.")
            }
        }
        .navigationTitle("Wish chip")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
