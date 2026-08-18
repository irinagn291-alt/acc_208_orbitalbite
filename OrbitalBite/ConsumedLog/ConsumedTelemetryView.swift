import SwiftData
import SwiftUI

struct ConsumedTelemetryView: View {
    @Environment(OrbitGate.self) private var gate
    @Environment(\.modelContext) private var ctx
    @Query(sort: \ConsumedSpark.stamped, order: .reverse) private var sparks: [ConsumedSpark]
    @State private var appear = false

    private var today: [ConsumedSpark] {
        sparks.filter { $0.solKey == SolStamp.key(for: Date()) }
    }

    var body: some View {
        ZStack {
            CosmicPalette.void.ignoresSafeArea()
            if today.isEmpty {
                GhostSignal(
                    art: "EmptyEaten",
                    headline: "No burn logged",
                    note: "Search or lock a product, then drop it into a meal window."
                )
            } else {
                List {
                    ForEach(BurnWindow.allCases) { window in
                        let rows = today.filter { $0.windowKey == window.rawValue }
                        if !rows.isEmpty {
                            Section {
                                ForEach(rows, id: \.sparkID) { row in
                                    telemetryRow(row)
                                        .listRowBackground(CosmicPalette.well.opacity(0.55))
                                        .opacity(appear ? 1 : 0)
                                        .offset(x: appear ? 0 : 24)
                                }
                                .onDelete { offsets in
                                    offsets.map { rows[$0] }.forEach(ctx.delete)
                                }
                            } header: {
                                HStack {
                                    Image(window.art)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 28, height: 28)
                                        .clipShape(Circle())
                                    Text(window.callsign)
                                        .foregroundStyle(CosmicPalette.accent)
                                }
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .onAppear {
                    withAnimation(OrbitMotion.ring) { appear = true }
                }
            }
        }
        .navigationTitle("Burn log")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    gate.seedDate = Date()
                    gate.push(.radar)
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(CosmicPalette.accent)
                }
            }
        }
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func telemetryRow(_ row: ConsumedSpark) -> some View {
        HStack {
            Circle()
                .fill(CosmicPalette.accent)
                .frame(width: 8, height: 8)
                .shadow(color: CosmicPalette.accent, radius: 4)
            VStack(alignment: .leading, spacing: 4) {
                Text(row.caption)
                    .font(.system(.body, design: .rounded).weight(.semibold))
                    .foregroundStyle(CosmicPalette.ink)
                Text("\(Int(row.grams)) g · P \(Int(row.protein))  C \(Int(row.carbs))  F \(Int(row.fat))")
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(CosmicPalette.mute)
            }
            Spacer()
            Text("\(Int(row.kcal.rounded()))")
                .font(.system(.headline, design: .monospaced))
                .foregroundStyle(CosmicPalette.accent)
        }
    }
}
