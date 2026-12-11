import SwiftUI
import UIKit

@main
struct TxSolveLauncherApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        DispatchQueue.main.async {
            for scene in application.connectedScenes {
                if let windowScene = scene as? UIWindowScene {
                    let screenBounds = windowScene.screen.bounds
                    for window in windowScene.windows {
                        window.frame = screenBounds
                        window.bounds = screenBounds
                        window.backgroundColor = UIColor(red: 0.06, green: 0.09, blue: 0.12, alpha: 1.0)
                    }
                }
            }
        }
        return true
    }
}
