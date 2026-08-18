import UIKit
@preconcurrency import Alamofire

final class OrbitLaunchHelm: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        OrbitWire.lockBeacon()
        return true
    }
}
