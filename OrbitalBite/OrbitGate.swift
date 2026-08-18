import SwiftData
import SwiftUI

enum DockPad: Int, CaseIterable, Identifiable {
    case calories, eaten, calendar, wish, scan
    var id: Int { rawValue }

    var title: String {
        switch self {
        case .calories: "Orbit"
        case .eaten: "Burn"
        case .calendar: "Windows"
        case .wish: "Vault"
        case .scan: "Lock"
        }
    }

    var glyph: String {
        switch self {
        case .calories: "TabKcal"
        case .eaten: "TabEaten"
        case .calendar: "TabCal"
        case .wish: "TabWish"
        case .scan: "TabScan"
        }
    }
}

enum OrbitLeaf: Hashable {
    case dossier(FuelDossier)
    case wishChip(UUID)
    case dayDeck(String)
    case radar
    case targets
    case assign(FuelDossier)
}

@Observable
final class OrbitGate {
    var pad: DockPad = .calories
    var calorieTrail: [OrbitLeaf] = []
    var eatenTrail: [OrbitLeaf] = []
    var calendarTrail: [OrbitLeaf] = []
    var wishTrail: [OrbitLeaf] = []
    var scanTrail: [OrbitLeaf] = []
    var seedDate: Date = Date()
    var seedWindow: BurnWindow = .lunch
    var driftDone: Bool = UserDefaults.standard.bool(forKey: "orbit.drift.completed")

    func sealDrift() {
        driftDone = true
        UserDefaults.standard.set(true, forKey: "orbit.drift.completed")
    }

    func push(_ leaf: OrbitLeaf) {
        switch pad {
        case .calories: calorieTrail.append(leaf)
        case .eaten: eatenTrail.append(leaf)
        case .calendar: calendarTrail.append(leaf)
        case .wish: wishTrail.append(leaf)
        case .scan: scanTrail.append(leaf)
        }
    }

    func openRadar(on date: Date, window: BurnWindow) {
        seedDate = date
        seedWindow = window
        push(.radar)
    }
}

struct OrbitGateDeck: View {
    @State private var gate = OrbitGate()
    @Environment(\.modelContext) private var ctx
    @Query private var anchors: [MassAnchor]
    @Query private var sparks: [ConsumedSpark]
    @Query private var panes: [FutureWindow]
    @Query private var chips: [WishChip]

    var body: some View {
        ZStack {
            CosmicPalette.void.ignoresSafeArea()
            if gate.driftDone {
                dockedShell
            } else {
                DriftOnboarding { gate.sealDrift() }
            }
        }
        .environment(gate)
        .onAppear {
            seedAnchorIfNeeded()
            fillSimulatorDemo()
        }
    }

    private var dockedShell: some View {
        VStack(spacing: 0) {
            ZStack {
                padStack(for: .calories, path: $gate.calorieTrail) { CalorieOrbitDeck() }
                    .opacity(gate.pad == .calories ? 1 : 0)
                    .allowsHitTesting(gate.pad == .calories)
                padStack(for: .eaten, path: $gate.eatenTrail) { ConsumedTelemetryView() }
                    .opacity(gate.pad == .eaten ? 1 : 0)
                    .allowsHitTesting(gate.pad == .eaten)
                padStack(for: .calendar, path: $gate.calendarTrail) { HorizonCalendarView() }
                    .opacity(gate.pad == .calendar ? 1 : 0)
                    .allowsHitTesting(gate.pad == .calendar)
                padStack(for: .wish, path: $gate.wishTrail) { WishConstellationView() }
                    .opacity(gate.pad == .wish ? 1 : 0)
                    .allowsHitTesting(gate.pad == .wish)
                padStack(for: .scan, path: $gate.scanTrail) { BeamCaptureDeck() }
                    .opacity(gate.pad == .scan ? 1 : 0)
                    .allowsHitTesting(gate.pad == .scan)
            }
            CosmicDock(pad: $gate.pad)
        }
    }

    private func padStack<Root: View>(for _: DockPad, path: Binding<[OrbitLeaf]>, @ViewBuilder root: () -> Root) -> some View {
        NavigationStack(path: path) {
            root()
                .navigationDestination(for: OrbitLeaf.self) { OrbitLeafDeck(leaf: $0) }
        }
    }

    private func seedAnchorIfNeeded() {
        if anchors.isEmpty {
            ctx.insert(MassAnchor(kcal: 2200, protein: 140, carbs: 220, fat: 70))
        }
    }

    private func fillSimulatorDemo() {
        #if targetEnvironment(simulator)
        guard !UserDefaults.standard.bool(forKey: "orbit.demo.v2") else { return }
        sparks.forEach { ctx.delete($0) }
        panes.forEach { ctx.delete($0) }
        chips.forEach { ctx.delete($0) }
        let cal = Calendar.current
        let today = Date()
        let yesterday = cal.date(byAdding: .day, value: -1, to: today) ?? today
        let tomorrow = cal.date(byAdding: .day, value: 1, to: today) ?? today
        let later = cal.date(byAdding: .day, value: 2, to: today) ?? today

        func spark(_ title: String, _ window: BurnWindow, _ kcal: Double, _ p: Double, _ c: Double, _ f: Double, _ grams: Double, _ day: Date) {
            ctx.insert(ConsumedSpark(
                solKey: SolStamp.key(for: day),
                windowKey: window.rawValue,
                caption: title,
                kcal: kcal, protein: p, carbs: c, fat: f,
                grams: grams, code: title.lowercased().replacingOccurrences(of: " ", with: "-")
            ))
        }

        spark("Stellar oats", .breakfast, 420, 18, 68, 9, 90, today)
        spark("Ion chicken bowl", .lunch, 540, 48, 42, 16, 320, today)
        spark("Nightfall salmon", .dinner, 610, 41, 28, 28, 220, today)
        spark("Drift yogurt", .snacks, 160, 12, 18, 4, 150, today)
        spark("Halo eggs", .breakfast, 380, 24, 8, 26, 180, yesterday)

        ctx.insert(FutureWindow(solKey: SolStamp.key(for: tomorrow), windowKey: BurnWindow.breakfast.rawValue, caption: "Dawn omelette", kcal: 390, protein: 26, carbs: 12, fat: 24, grams: 200, code: "dawn-omelette"))
        ctx.insert(FutureWindow(solKey: SolStamp.key(for: tomorrow), windowKey: BurnWindow.lunch.rawValue, caption: "Zenith ramen", kcal: 580, protein: 22, carbs: 74, fat: 18, grams: 450, code: "zenith-ramen"))
        ctx.insert(FutureWindow(solKey: SolStamp.key(for: later), windowKey: BurnWindow.dinner.rawValue, caption: "Orbit stew", kcal: 520, protein: 34, carbs: 40, fat: 20, grams: 350, code: "orbit-stew"))

        OrbitShelf.stock.prefix(6).forEach { ctx.insert(WishChip(from: $0)) }
        UserDefaults.standard.set(true, forKey: "orbit.demo.v2")
        #endif
    }
}

struct OrbitLeafDeck: View {
    let leaf: OrbitLeaf

    var body: some View {
        switch leaf {
        case .dossier(let d): FuelDossierView(dossier: d)
        case .wishChip(let id): WishChipDetailView(chipID: id)
        case .dayDeck(let key): WindowDayDeck(solKey: key)
        case .radar: RadarSearchDeck()
        case .targets: MassTargetsDeck()
        case .assign(let d): AssignBurnDeck(dossier: d)
        }
    }
}

struct CosmicDock: View {
    @Binding var pad: DockPad

    var body: some View {
        HStack(spacing: 0) {
            ForEach(DockPad.allCases) { item in
                Button {
                    withAnimation(OrbitMotion.slam) { pad = item }
                } label: {
                    VStack(spacing: 4) {
                        Image(item.glyph)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 28, height: 28)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(pad == item ? CosmicPalette.accent : .clear, lineWidth: 1.4))
                            .scaleEffect(pad == item ? 1.12 : 0.92)
                        Text(item.title)
                            .font(.system(size: 9, weight: .semibold, design: .rounded))
                            .foregroundStyle(pad == item ? CosmicPalette.accent : CosmicPalette.mute)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 6)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Rectangle().fill(CosmicPalette.accent.opacity(0.25)).frame(height: 0.6)
        }
    }
}
