import SwiftData
import SwiftUI

struct AssignBurnDeck: View {
    let dossier: FuelDossier
    @Environment(OrbitGate.self) private var gate
    @Environment(\.modelContext) private var ctx
    @Query private var wishes: [WishChip]
    @State private var grams: Double = 100
    @State private var window: BurnWindow
    @State private var day: Date
    @State private var stampOn = false
    @State private var note = ""

    init(dossier: FuelDossier) {
        self.dossier = dossier
        _window = State(initialValue: BurnWindow.lunch)
        _day = State(initialValue: Date())
    }

    private var scaled: (kcal: Double, protein: Double, carbs: Double, fat: Double) {
        dossier.scaled(grams: grams)
    }

    var body: some View {
        ZStack {
            CosmicPalette.void.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 18) {
                    Text(dossier.title)
                        .font(.system(.title3, design: .rounded).weight(.bold))
                        .foregroundStyle(CosmicPalette.ink)
                        .multilineTextAlignment(.center)

                    GlassPane {
                        VStack(alignment: .leading, spacing: 12) {
                            Stepper("Mass \(Int(grams)) g", value: $grams, in: 25...500, step: 25)
                                .font(.system(.headline, design: .monospaced))
                                .foregroundStyle(CosmicPalette.accent)
                            Text("\(Int(scaled.kcal.rounded())) kcal · P \(Int(scaled.protein))  C \(Int(scaled.carbs))  F \(Int(scaled.fat))")
                                .font(.system(.caption, design: .monospaced))
                                .foregroundStyle(CosmicPalette.mute)
                        }
                    }

                    GlassPane {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Window")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundStyle(CosmicPalette.mute)
                            Picker("Window", selection: $window) {
                                ForEach(BurnWindow.allCases) { w in
                                    Text(w.callsign).tag(w)
                                }
                            }
                            .pickerStyle(.wheel)
                            .frame(height: 110)
                            DatePicker("Sol", selection: $day, displayedComponents: .date)
                                .colorScheme(.dark)
                                .tint(CosmicPalette.accent)
                        }
                    }

                    CyanPill(title: "Commit as burned") { commitBurn() }
                    Button("Park on this sol") { parkFuture() }
                        .font(.system(.headline, design: .rounded))
                        .foregroundStyle(CosmicPalette.accent)
                    Button(wishes.contains(where: { $0.code == dossier.code }) ? "Already vaulted" : "Stash wish") {
                        stashWish()
                    }
                    .disabled(wishes.contains(where: { $0.code == dossier.code }))
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(CosmicPalette.mute)

                    if stampOn {
                        Text(note)
                            .font(.system(.footnote, design: .rounded))
                            .foregroundStyle(CosmicPalette.accent)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .padding(18)
            }
        }
        .navigationTitle("Assign burn")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {
            window = gate.seedWindow
            day = gate.seedDate
        }
    }

    private func commitBurn() {
        let s = scaled
        ctx.insert(
            ConsumedSpark(
                solKey: SolStamp.key(for: day),
                windowKey: window.rawValue,
                caption: dossier.title,
                kcal: s.kcal,
                protein: s.protein,
                carbs: s.carbs,
                fat: s.fat,
                grams: grams,
                code: dossier.code
            )
        )
        bang("Burn locked into the log.")
        gate.pad = .eaten
    }

    private func parkFuture() {
        let s = scaled
        ctx.insert(
            FutureWindow(
                solKey: SolStamp.key(for: day),
                windowKey: window == .snacks ? BurnWindow.dinner.rawValue : window.rawValue,
                caption: dossier.title,
                kcal: s.kcal,
                protein: s.protein,
                carbs: s.carbs,
                fat: s.fat,
                grams: grams,
                code: dossier.code
            )
        )
        bang("Window plotted.")
        gate.pad = .calendar
        gate.calendarTrail.append(.dayDeck(SolStamp.key(for: day)))
    }

    private func stashWish() {
        guard !wishes.contains(where: { $0.code == dossier.code }) else { return }
        ctx.insert(WishChip(from: dossier))
        bang("Chip vaulted.")
        gate.pad = .wish
    }

    private func bang(_ text: String) {
        note = text
        withAnimation(OrbitMotion.slam) { stampOn = true }
    }
}
