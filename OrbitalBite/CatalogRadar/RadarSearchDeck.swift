import SwiftUI

struct RadarSearchDeck: View {
    @Environment(OrbitGate.self) private var gate
    @State private var needle = ""
    @State private var hits: [FuelDossier] = OrbitShelf.stock
    @State private var hunting = false
    @State private var fault = ""

    var body: some View {
        ZStack {
            CosmicPalette.void.ignoresSafeArea()
            VStack(spacing: 12) {
                HStack {
                    TextField("Search the open catalog", text: $needle)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(12)
                        .background(CosmicPalette.well, in: RoundedRectangle(cornerRadius: 14))
                    Button { Task { await sweep() } } label: {
                        Image(systemName: "dot.radiowaves.forward")
                            .foregroundStyle(CosmicPalette.void)
                            .padding(12)
                            .background(CosmicPalette.accent, in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(hunting)
                }
                .padding(.horizontal)

                if hunting {
                    ProgressView("Sweeping radar…").tint(CosmicPalette.accent)
                    Spacer()
                } else if !fault.isEmpty {
                    Text(fault).foregroundStyle(CosmicPalette.fat).font(.footnote).padding(.horizontal)
                    Spacer()
                } else if hits.isEmpty {
                    GhostSignal(
                        art: "EmptySearch",
                        headline: "No contacts",
                        note: "Type a product name or jump to Lock to scan a barcode."
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(hits) { item in
                                Button { gate.push(.dossier(item)) } label: {
                                    GlassPane {
                                        HStack(spacing: 12) {
                                            FuelThumb(path: item.imagePath)
                                                .frame(width: 56, height: 56)
                                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(item.title)
                                                    .font(.system(.body, design: .rounded).weight(.semibold))
                                                    .foregroundStyle(CosmicPalette.ink)
                                                    .multilineTextAlignment(.leading)
                                                Text(item.brand.isEmpty ? "\(Int(item.kcal100)) kcal / 100g" : item.brand)
                                                    .font(.system(.caption, design: .monospaced))
                                                    .foregroundStyle(CosmicPalette.mute)
                                            }
                                            Spacer(minLength: 0)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                    }
                }
            }
            .padding(.top, 8)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .navigationTitle("Catalog radar")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { if hits.isEmpty { hits = OrbitShelf.stock } }
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func sweep() async {
        fault = ""
        let q = needle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else {
            hits = OrbitShelf.stock
            return
        }
        hunting = true
        defer { hunting = false }
        do {
            let remote = try await WorldFuelRelay.shared.radar(needle: q)
            let local = OrbitShelf.match(q)
            var seen = Set(remote.map(\.code))
            var merged = remote
            for item in local where seen.insert(item.code).inserted { merged.append(item) }
            hits = merged
            if hits.isEmpty { fault = "Radar is quiet. Try another name."; hits = OrbitShelf.stock }
        } catch {
            fault = "Telemetry failed. Check the link and retry."
            hits = OrbitShelf.match(q)
        }
    }
}
