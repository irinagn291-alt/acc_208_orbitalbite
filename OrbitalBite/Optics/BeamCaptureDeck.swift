import SwiftUI

struct BeamCaptureDeck: View {
    @Environment(OrbitGate.self) private var gate
    @State private var manual = ""
    @State private var hunting = false
    @State private var fault = ""
    @State private var pulse = false

    var body: some View {
        ZStack {
            CosmicPalette.void.ignoresSafeArea()
            VStack(spacing: 14) {
                ZStack {
                    if BeamOptics.live {
                        BeamLens { raw in
                            Task { await seize(raw) }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    } else {
                        RoundedRectangle(cornerRadius: 22, style: .continuous).fill(CosmicPalette.well)
                        VStack(spacing: 10) {
                            Text("Hold a barcode in the beam")
                                .font(.system(.headline, design: .rounded))
                                .foregroundStyle(CosmicPalette.ink)
                            Text("No camera here — lock a sample below")
                                .font(.system(.footnote, design: .rounded))
                                .foregroundStyle(CosmicPalette.mute)
                            HStack {
                                ForEach(BeamBeacons.locked, id: \.code) { row in
                                    Button { Task { await seize(row.code) } } label: {
                                        Text(row.name)
                                            .font(.system(.caption, design: .rounded).weight(.semibold))
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 8)
                                            .background(CosmicPalette.accent, in: Capsule())
                                            .foregroundStyle(CosmicPalette.void)
                                            .contentShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding()
                    }
                    BeamReticle()
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(CosmicPalette.accent.opacity(pulse ? 1 : 0.25), lineWidth: 3)
                        .shadow(color: CosmicPalette.accent.opacity(pulse ? 0.8 : 0.1), radius: pulse ? 18 : 2)
                        .padding(8)
                }
                .frame(maxHeight: 420)
                .onAppear {
                    withAnimation(.easeInOut(duration: 1.05).repeatForever(autoreverses: true)) {
                        pulse = true
                    }
                }

                HStack {
                    TextField("EAN / UPC / OFF link", text: $manual)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.asciiCapable)
                        .padding(12)
                        .background(CosmicPalette.well, in: RoundedRectangle(cornerRadius: 14))
                    Button {
                        Task { await seize(manual) }
                    } label: {
                        Image(systemName: "dot.radiowaves.left.and.right")
                            .foregroundStyle(CosmicPalette.void)
                            .padding(12)
                            .background(CosmicPalette.accent, in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(manual.isEmpty || hunting)
                }
                .padding(.horizontal)

                if hunting {
                    ProgressView("Locking telemetry…")
                        .tint(CosmicPalette.accent)
                        .foregroundStyle(CosmicPalette.mute)
                }
                if !fault.isEmpty {
                    Text(fault)
                        .font(.system(.footnote, design: .rounded))
                        .foregroundStyle(CosmicPalette.fat)
                }
                Spacer()
            }
            .padding(.top, 8)
        }
        .navigationTitle("Lock product")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func seize(_ raw: String) async {
        guard !hunting else { return }
        let codes = PayloadCodeUnscrambler.candidates(from: raw)
        guard !codes.isEmpty else {
            fault = "Could not read a product code from that beam."
            return
        }
        hunting = true
        fault = ""
        defer { hunting = false }
        do {
            let dossier = try await WorldFuelRelay.shared.lock(codes: codes)
            gate.push(.dossier(dossier))
        } catch {
            fault = "Telemetry failed. Product not in the open catalog."
        }
    }
}
