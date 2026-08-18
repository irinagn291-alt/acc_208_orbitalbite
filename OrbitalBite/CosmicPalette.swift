import SwiftUI

enum CosmicPalette {
    static let void = Color(red: 0.027, green: 0.051, blue: 0.094)
    static let well = Color(red: 0.071, green: 0.141, blue: 0.247)
    static let hull = Color(red: 0.043, green: 0.122, blue: 0.227)
    static let secondary = Color(red: 0.102, green: 0.227, blue: 0.420)
    static let accent = Color(red: 0.176, green: 0.886, blue: 0.902)
    static let ink = Color(red: 0.910, green: 0.957, blue: 1.0)
    static let mute = Color(red: 0.545, green: 0.639, blue: 0.780)
    static let protein = Color(red: 0.45, green: 0.95, blue: 0.72)
    static let carbs = Color(red: 0.98, green: 0.78, blue: 0.32)
    static let fat = Color(red: 0.98, green: 0.46, blue: 0.55)
}

enum OrbitMotion {
    static let ring = Animation.spring(duration: 1.15, bounce: 0.22)
    static let slam = Animation.spring(duration: 0.55, bounce: 0.42)
    static let drift = Animation.easeInOut(duration: 0.8)
}
