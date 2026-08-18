import Foundation

enum OrbitShelf {
    static let stock: [FuelDossier] = [
        item("plasma-gel", "Plasma gel pack", "Apogee", "OrbitBar", 210, 19, 8, 11),
        item("ion-fizz", "Ion fizz", "CyanWell", "OrbitTonic", 12, 0, 3, 0),
        item("meteor-mix", "Meteor trail mix", "SolKitchen", "OrbitNuts", 510, 16, 28, 38),
        item("halo-mash", "Halo mash", "SolKitchen", "OrbitOats", 290, 9, 48, 6),
        item("vector-bird", "Vector bird cut", "Apogee", "OrbitChicken", 148, 27, 1, 3),
        item("void-grain", "Void grain", "CyanWell", "OrbitRice", 333, 7, 72, 1)
    ]

    static func match(_ q: String) -> [FuelDossier] {
        let n = q.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !n.isEmpty else { return stock }
        return stock.filter { $0.title.lowercased().contains(n) || $0.code.lowercased().contains(n) }
    }

    private static func item(_ code: String, _ title: String, _ brand: String, _ art: String, _ kcal: Double, _ p: Double, _ c: Double, _ f: Double) -> FuelDossier {
        FuelDossier(code: code, title: title, brand: brand, kcal100: kcal, protein100: p, carbs100: c, fat100: f, fiber100: 4, sugar100: 6, salt100: 0.2, imagePath: art)
    }
}

enum RelayFault: Error, Sendable {
    case deadLink
    case vacant
    case warped
}

actor WorldFuelRelay {
    static let shared = WorldFuelRelay()

    private let session: URLSession

    init() {
        let cfg = URLSessionConfiguration.ephemeral
        cfg.timeoutIntervalForRequest = 18
        cfg.httpAdditionalHeaders = [
            "User-Agent": "OrbitalBite/1.0 (iOS; calorie orbit tracker; +https://orbitalbite.app)"
        ]
        session = URLSession(configuration: cfg)
    }

    func radar(needle: String) async throws -> [FuelDossier] {
        var parts = URLComponents(string: "https://world.openfoodfacts.org/cgi/search.pl")
        parts?.queryItems = [
            URLQueryItem(name: "search_terms", value: needle),
            URLQueryItem(name: "search_simple", value: "1"),
            URLQueryItem(name: "action", value: "process"),
            URLQueryItem(name: "json", value: "1"),
            URLQueryItem(name: "page_size", value: "24")
        ]
        guard let url = parts?.url else { throw RelayFault.deadLink }
        let blob = try await pull(url)
        guard let products = blob["products"] as? [[String: Any]] else { throw RelayFault.warped }
        return products.compactMap(Self.digest)
    }

    func lock(codes: [String]) async throws -> FuelDossier {
        var last: RelayFault = .vacant
        for code in codes {
            guard let url = URL(string: "https://world.openfoodfacts.org/api/v2/product/\(code).json") else { continue }
            do {
                let blob = try await pull(url)
                let status = blob["status"] as? Int ?? 1
                if status == 1, let product = blob["product"] as? [String: Any], let dossier = Self.digest(product) {
                    return dossier
                }
                last = .vacant
            } catch {
                last = .deadLink
            }
        }
        throw last
    }

    private func pull(_ url: URL) async throws -> [String: Any] {
        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw RelayFault.deadLink
        }
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw RelayFault.warped
        }
        return json
    }

    private static func digest(_ product: [String: Any]) -> FuelDossier? {
        let code = string(product["code"]) ?? string(product["_id"]) ?? ""
        let title = string(product["product_name"]) ?? string(product["product_name_en"]) ?? ""
        guard !title.isEmpty else { return nil }
        let nutriments = product["nutriments"] as? [String: Any] ?? [:]
        return FuelDossier(
            code: code.isEmpty ? title : code,
            title: title,
            brand: string(product["brands"]) ?? "",
            kcal100: kcal(from: nutriments),
            protein100: num(nutriments, "proteins_100g"),
            carbs100: num(nutriments, "carbohydrates_100g"),
            fat100: num(nutriments, "fat_100g"),
            fiber100: num(nutriments, "fiber_100g"),
            sugar100: num(nutriments, "sugars_100g"),
            salt100: num(nutriments, "salt_100g"),
            imagePath: string(product["image_front_url"]) ?? string(product["image_url"]) ?? ""
        )
    }

    private static func kcal(from nutriments: [String: Any]) -> Double {
        let direct = num(nutriments, "energy-kcal_100g")
        if direct > 0 { return direct }
        let kj = num(nutriments, "energy_100g")
        return kj > 0 ? kj / 4.184 : 0
    }

    private static func num(_ dict: [String: Any], _ key: String) -> Double {
        if let d = dict[key] as? Double { return d }
        if let i = dict[key] as? Int { return Double(i) }
        if let s = dict[key] as? String { return Double(s) ?? 0 }
        return 0
    }

    private static func string(_ any: Any?) -> String? {
        guard let s = any as? String else { return nil }
        let t = s.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? nil : t
    }
}

enum PayloadCodeUnscrambler {
    static func candidates(from raw: String) -> [String] {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        var bucket: [String] = []
        if let url = URL(string: trimmed), let last = url.pathComponents.last, last.contains(where: \.isNumber) {
            bucket.append(digits(last))
        }
        let groups = trimmed.split { !$0.isNumber }
        for g in groups where (8...14).contains(g.count) {
            bucket.append(String(g))
        }
        if trimmed.allSatisfy(\.isNumber), (8...14).contains(trimmed.count) {
            bucket.insert(trimmed, at: 0)
        }
        for c in Array(bucket) where c.count == 12 { bucket.append("0" + c) }
        var seen = Set<String>()
        return bucket.filter { !$0.isEmpty && seen.insert($0).inserted }
    }

    private static func digits(_ s: String) -> String {
        s.filter(\.isNumber)
    }
}
