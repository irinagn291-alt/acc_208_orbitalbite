import SwiftData
import SwiftUI

struct MassTargetsDeck: View {
    @Query private var anchors: [MassAnchor]

    var body: some View {
        ZStack {
            CosmicPalette.void.ignoresSafeArea()
            Form {
                if let anchor = anchors.first {
                    Section("Calorie apogee") {
                        slider("kcal", value: Bindable(anchor).kcal, range: 1200...4000)
                    }
                    Section("Macro mass") {
                        slider("Protein g", value: Bindable(anchor).protein, range: 40...250)
                        slider("Carbs g", value: Bindable(anchor).carbs, range: 40...450)
                        slider("Fat g", value: Bindable(anchor).fat, range: 20...160)
                    }
                }
                Section("Signal") {
                    Link("Contact us", destination: OrbitBeacon.groundLink)
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(CosmicPalette.accent)
                        .listRowBackground(CosmicPalette.well.opacity(0.7))
                }
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("Mass targets")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private func slider(_ title: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading) {
            Text("\(title)  \(Int(value.wrappedValue.rounded()))")
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(CosmicPalette.ink)
            Slider(value: value, in: range, step: 5)
                .tint(CosmicPalette.accent)
        }
        .listRowBackground(CosmicPalette.well.opacity(0.7))
    }
}
