import SwiftData
import SwiftUI

struct CalorieOrbitDeck: View {
    @Environment(OrbitGate.self) private var gate
    @Query private var sparks: [ConsumedSpark]
    @Query private var anchors: [MassAnchor]

    private var todayKey: String { SolStamp.key(for: Date()) }
    private var today: [ConsumedSpark] { sparks.filter { $0.solKey == todayKey } }
    private var eatenKcal: Double { today.reduce(0) { $0 + $1.kcal } }
    private var eatenP: Double { today.reduce(0) { $0 + $1.protein } }
    private var eatenC: Double { today.reduce(0) { $0 + $1.carbs } }
    private var eatenF: Double { today.reduce(0) { $0 + $1.fat } }
    private var goal: MassAnchor { anchors.first ?? MassAnchor(kcal: 2200, protein: 140, carbs: 220, fat: 70) }

    var body: some View {
        ZStack {
            CosmicPalette.void.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 28) {
                    ZStack {
                        HaloRing(progress: goal.kcal == 0 ? 0 : eatenKcal / goal.kcal)
                            .frame(width: 236, height: 236)
                        VStack(spacing: 4) {
                            Text("\(Int(eatenKcal.rounded()))")
                                .font(.system(size: 44, weight: .bold, design: .monospaced))
                                .foregroundStyle(CosmicPalette.ink)
                                .contentTransition(.numericText())
                            Text("/ \(Int(goal.kcal)) kcal")
                                .font(.system(.caption, design: .rounded))
                                .foregroundStyle(CosmicPalette.mute)
                        }
                    }
                    .padding(.top, 12)

                    HStack(spacing: 12) {
                        satellite("P", eatenP, goal.protein, CosmicPalette.protein)
                        satellite("C", eatenC, goal.carbs, CosmicPalette.carbs)
                        satellite("F", eatenF, goal.fat, CosmicPalette.fat)
                    }
                    .padding(.horizontal)

                    weekArc
                        .padding(.horizontal)

                    if today.isEmpty {
                        GhostSignal(
                            art: "EmptyKcal",
                            headline: "No signal today",
                            note: "Lock a product and the halo will start filling."
                        )
                        .frame(height: 280)
                    }
                }
                .padding(.bottom, 24)
            }
        }
        .navigationTitle("Calorie orbit")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Apogee") { gate.push(.targets) }
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(CosmicPalette.accent)
            }
        }
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func satellite(_ mark: String, _ value: Double, _ cap: Double, _ tint: Color) -> some View {
        VStack(spacing: 8) {
            HaloRing(progress: cap == 0 ? 0 : value / cap, tint: tint)
                .frame(width: 72, height: 72)
            Text(mark)
                .font(.system(.caption, design: .rounded).weight(.bold))
                .foregroundStyle(tint)
            Text("\(Int(value.rounded()))g")
                .font(.system(.caption2, design: .monospaced))
                .foregroundStyle(CosmicPalette.mute)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(CosmicPalette.well.opacity(0.7), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var weekArc: some View {
        let days = SolStamp.trailingDays(7)
        return GlassPane {
            VStack(alignment: .leading, spacing: 12) {
                Text("Seven-sol trail")
                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                    .foregroundStyle(CosmicPalette.mute)
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(days, id: \.self) { day in
                        let key = SolStamp.key(for: day)
                        let sum = sparks.filter { $0.solKey == key }.reduce(0) { $0 + $1.kcal }
                        let h = max(8, min(86, (sum / max(goal.kcal, 1)) * 86))
                        VStack(spacing: 6) {
                            Capsule()
                                .fill(CosmicPalette.accent.opacity(SolStamp.isToday(day) ? 1 : 0.45))
                                .frame(width: 10, height: h)
                                .shadow(color: CosmicPalette.accent.opacity(0.4), radius: 4)
                            Text(SolStamp.shortLabel(day).prefix(2))
                                .font(.system(size: 9, design: .rounded))
                                .foregroundStyle(CosmicPalette.mute)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 110)
            }
        }
    }
}
