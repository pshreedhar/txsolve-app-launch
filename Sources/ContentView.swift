import SwiftUI
import WebKit
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var activeURL: URL?
    @State private var pageTitle: String = ""

    private let stockRoIURL = URL(string: "https://www.txsolve.com/stockroi99")!
    private let deepPocketURL = URL(string: "https://www.txsolve.com/testdp")!

    var body: some View {
        NavigationStack {
            if let url = activeURL {
                VStack(spacing: 0) {
                    FullCapabilityWebView(url: url, title: $pageTitle)
                        .ignoresSafeArea(edges: .bottom)
                }
                .navigationTitle(pageTitle.isEmpty ? "TxSolve" : pageTitle)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button(action: {
                            activeURL = nil
                            pageTitle = ""
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                Text("Home")
                            }
                        }
                    }
                }
            } else {
                VStack(spacing: 24) {
                    Spacer()

                    Text("TxSolve")
                        .font(.largeTitle.bold())
                        .padding(.bottom, 16)

                    Button(action: {
                        activeURL = stockRoIURL
                    }) {
                        Text("StockRoI")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.blue)
                            .cornerRadius(14)
                    }

                    Button(action: {
                        activeURL = deepPocketURL
                    }) {
                        Text("DeepPocket")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.green)
                            .cornerRadius(14)
                    }

                    Spacer()
                }
                .padding(.horizontal, 32)
            }
        }
    }
}

struct FullCapabilityWebView: UIViewRepresentable {
    let url: URL
    @Binding var title: String

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> WKWebView {
        let preferences = WKWebpagePreferences()
        preferences.allowsContentJavaScript = true

        let config = WKWebViewConfiguration()
        config.defaultWebpagePreferences = preferences
        config.allowsInlineMediaPlayback = true
        config.allowsAirPlayForMediaPlayback = true
        config.allowsPictureInPictureMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.websiteDataStore = .default()

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.allowsBackForwardNavigationGestures = true
        webView.allowsLinkPreview = true

        // Standard mobile Safari User-Agent for proper mobile viewport scaling
        webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1"

        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        var parent: FullCapabilityWebView

        init(_ parent: FullCapabilityWebView) {
            self.parent = parent
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            DispatchQueue.main.async {
                self.parent.title = webView.title ?? ""
            }
        }

        // Open target="_blank" or window.open() links in the same WebView
        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if navigationAction.targetFrame == nil {
                webView.load(navigationAction.request)
            }
            return nil
        }

        // JavaScript alert() support
        func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
            presentAlert(alert)
        }

        // JavaScript confirm() support
        func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
            let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(false) })
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
            presentAlert(alert)
        }

        private func presentAlert(_ alert: UIAlertController) {
            guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let root = scene.windows.first?.rootViewController else { return }
            root.present(alert, animated: true)
        }
    }
}
