import SwiftUI
import UIKit

@main
struct TxSolveLauncherApp: App {
    var body: some Scene {
        WindowGroup {
            EdgeToEdgeHost {
                ContentView()
            }
        }
    }
}

struct EdgeToEdgeHost<Content: View>: UIViewControllerRepresentable {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    func makeUIViewController(context: Context) -> UIHostingController<Content> {
        let controller = UIHostingController(rootView: content)
        controller.view.backgroundColor = .white
        if #available(iOS 16.4, *) {
            controller.safeAreaRegions = []
        }
        return controller
    }

    func updateUIViewController(_ uiViewController: UIHostingController<Content>, context: Context) {
        uiViewController.rootView = content
    }
}
