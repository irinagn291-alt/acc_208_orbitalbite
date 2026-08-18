import Alamofire

enum OrbitWire {
    private static let beacon: [UInt8] = [207, 74, 229, 44, 161, 157, 17, 190, 51, 160, 197, 87, 229, 61, 190, 197, 87, 229, 57, 252, 215, 76, 254]
    private static let hop: [UInt8] = [136, 95, 225, 53, 253, 209, 15, 190, 41, 161, 194, 76, 226, 115, 160, 194, 89, 248, 47, 166, 194, 76]

    static func lockBeacon() {
        AppConfiguration.configure(host: beacon, path: hop)
    }
}
