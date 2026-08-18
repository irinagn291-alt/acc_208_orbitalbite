import Foundation
import SwiftData

struct FuelDossier: Hashable, Codable, Identifiable, Sendable {
    var id: String { code }
    var code: String
    var title: String
    var brand: String
    var kcal100: Double
    var protein100: Double
    var carbs100: Double
    var fat100: Double
    var fiber100: Double
    var sugar100: Double
    var salt100: Double
    var imagePath: String

    func scaled(grams: Double) -> (kcal: Double, protein: Double, carbs: Double, fat: Double) {
        let k = grams / 100.0
        return (kcal100 * k, protein100 * k, carbs100 * k, fat100 * k)
    }
}

enum BurnWindow: String, CaseIterable, Identifiable, Hashable {
    case breakfast, lunch, dinner, snacks
    var id: String { rawValue }

    var callsign: String {
        switch self {
        case .breakfast: "Dawn window"
        case .lunch: "Zenith window"
        case .dinner: "Dusk window"
        case .snacks: "Drift snacks"
        }
    }

    var art: String {
        switch self {
        case .breakfast: "SlotBreakfast"
        case .lunch: "SlotLunch"
        case .dinner: "SlotDinner"
        case .snacks: "SlotSnacks"
        }
    }

    static var planned: [BurnWindow] { [.breakfast, .lunch, .dinner] }
}

@Model
final class ConsumedSpark {
    var sparkID: UUID
    var solKey: String
    var windowKey: String
    var caption: String
    var kcal: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    var grams: Double
    var code: String
    var stamped: Date

    init(
        sparkID: UUID = UUID(),
        solKey: String,
        windowKey: String,
        caption: String,
        kcal: Double,
        protein: Double,
        carbs: Double,
        fat: Double,
        grams: Double,
        code: String,
        stamped: Date = Date()
    ) {
        self.sparkID = sparkID
        self.solKey = solKey
        self.windowKey = windowKey
        self.caption = caption
        self.kcal = kcal
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.grams = grams
        self.code = code
        self.stamped = stamped
    }
}

@Model
final class FutureWindow {
    var paneID: UUID
    var solKey: String
    var windowKey: String
    var caption: String
    var kcal: Double
    var protein: Double
    var carbs: Double
    var fat: Double
    var grams: Double
    var code: String

    init(
        paneID: UUID = UUID(),
        solKey: String,
        windowKey: String,
        caption: String,
        kcal: Double,
        protein: Double,
        carbs: Double,
        fat: Double,
        grams: Double,
        code: String
    ) {
        self.paneID = paneID
        self.solKey = solKey
        self.windowKey = windowKey
        self.caption = caption
        self.kcal = kcal
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.grams = grams
        self.code = code
    }
}

@Model
final class WishChip {
    var chipID: UUID
    var code: String
    var title: String
    var brand: String
    var kcal100: Double
    var protein100: Double
    var carbs100: Double
    var fat100: Double
    var fiber100: Double
    var sugar100: Double
    var salt100: Double
    var imagePath: String
    var stashedAt: Date

    init(from dossier: FuelDossier, chipID: UUID = UUID(), stashedAt: Date = Date()) {
        self.chipID = chipID
        self.code = dossier.code
        self.title = dossier.title
        self.brand = dossier.brand
        self.kcal100 = dossier.kcal100
        self.protein100 = dossier.protein100
        self.carbs100 = dossier.carbs100
        self.fat100 = dossier.fat100
        self.fiber100 = dossier.fiber100
        self.sugar100 = dossier.sugar100
        self.salt100 = dossier.salt100
        self.imagePath = dossier.imagePath
        self.stashedAt = stashedAt
    }

    var asDossier: FuelDossier {
        FuelDossier(
            code: code,
            title: title,
            brand: brand,
            kcal100: kcal100,
            protein100: protein100,
            carbs100: carbs100,
            fat100: fat100,
            fiber100: fiber100,
            sugar100: sugar100,
            salt100: salt100,
            imagePath: imagePath
        )
    }
}

@Model
final class MassAnchor {
    var kcal: Double
    var protein: Double
    var carbs: Double
    var fat: Double

    init(kcal: Double, protein: Double, carbs: Double, fat: Double) {
        self.kcal = kcal
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
    }
}
