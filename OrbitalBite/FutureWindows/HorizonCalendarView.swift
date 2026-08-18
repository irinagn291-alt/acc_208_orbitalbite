import SwiftData
import SwiftUI

struct HorizonCalendarView: View {
    @Environment(OrbitGate.self) private var gate
    @Query private var panes: [FutureWindow]
    @State private var picked = SolStamp.key(for: Date())

    private var days: [Date] { SolStamp.upcomingDays(14) }

    var body: some View {
        ZStack {
            CosmicPalette.void.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Future windows")
                        .font(.system(.title2, design: .rounded).weight(.bold))
                        .foregroundStyle(CosmicPalette.ink)
                        .padding(.horizontal)
                        .padding(.bottom, 12)

                    ForEach(days, id: \.self) { day in
                        let key = SolStamp.key(for: day)
                        let count = panes.filter { $0.solKey == key }.count
                        Button {
                            withAnimation(OrbitMotion.slam) { picked = key }
                        } label: {
                            HStack(spacing: 14) {
                                Circle()
                                    .fill(picked == key ? CosmicPalette.accent : CosmicPalette.well)
                                    .frame(width: 12, height: 12)
                                    .shadow(color: CosmicPalette.accent.opacity(picked == key ? 0.6 : 0), radius: 6)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(SolStamp.longLabel(day))
                                        .font(.system(.body, design: .rounded).weight(.semibold))
                                        .foregroundStyle(CosmicPalette.ink)
                                    Text(count == 0 ? "no panes parked" : "\(count) pane\(count == 1 ? "" : "s")")
                                        .font(.system(.caption, design: .monospaced))
                                        .foregroundStyle(CosmicPalette.mute)
                                }
                                Spacer()
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        if picked == key {
                            WindowDayDeck(solKey: key)
                                .padding(.bottom, 8)
                        }
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}

struct WindowDayDeck: View {
    let solKey: String
    @Environment(OrbitGate.self) private var gate
    @Environment(\.modelContext) private var ctx
    @Query private var panes: [FutureWindow]

    private var date: Date {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.date(from: solKey) ?? Date()
    }

    var body: some View {
        VStack(spacing: 10) {
            ForEach(BurnWindow.planned) { window in
                let rows = panes.filter { $0.solKey == solKey && $0.windowKey == window.rawValue }
                GlassPane {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(window.callsign)
                                .font(.system(.headline, design: .rounded))
                                .foregroundStyle(CosmicPalette.ink)
                            Spacer()
                            Text("\(Int(rows.reduce(0) { $0 + $1.kcal }.rounded())) kcal")
                                .font(.system(.caption, design: .monospaced))
                                .foregroundStyle(CosmicPalette.mute)
                            Button {
                                gate.seedDate = date
                                gate.seedWindow = window
                                gate.push(.radar)
                            } label: {
                                Image(systemName: "plus")
                                    .foregroundStyle(CosmicPalette.void)
                                    .padding(7)
                                    .background(CosmicPalette.accent, in: Circle())
                            }
                            .buttonStyle(.plain)
                        }
                        if rows.isEmpty {
                            Text("No fuel parked.")
                                .font(.system(.footnote, design: .rounded))
                                .foregroundStyle(CosmicPalette.mute)
                        } else {
                            ForEach(rows, id: \.paneID) { row in
                                HStack {
                                    Text(row.caption).foregroundStyle(CosmicPalette.ink)
                                    Spacer()
                                    Text("\(Int(row.kcal.rounded()))")
                                        .font(.system(.subheadline, design: .monospaced))
                                        .foregroundStyle(CosmicPalette.accent)
                                    Button { ctx.delete(row) } label: {
                                        Image(systemName: "xmark").font(.caption).foregroundStyle(CosmicPalette.mute)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .navigationTitle(SolStamp.longLabel(date))
        .navigationBarTitleDisplayMode(.inline)
    }
}
