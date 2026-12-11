import SwiftUI
import WebKit

struct ContentView: View {
    @State private var activeURL: URL?
    @State private var pageTitle: String = ""

    private let stockRoIURL = URL(string: "https://www.txsolve.com/stockroi99")!
    private let deepPocketURL = URL(string: "https://www.txsolve.com/testdp")!

    var body: some View {
        GeometryReader { proxy in
            let topInset = proxy.safeAreaInsets.top

            ZStack(alignment: .top) {
                Color.white
                    .edgesIgnoringSafeArea(.all)

                if let url = activeURL {
                    VStack(spacing: 0) {
                        // Top spacer matching exact Dynamic Island / status bar height so bar isn't covered
                        Color(.systemGray6)
                            .frame(height: topInset)

                        // Slim 26pt bar with Home button and centered title
                        HStack(spacing: 6) {
                            Button(action: {
                                activeURL = nil
                                pageTitle = ""
                            }) {
                                HStack(spacing: 2) {
                                    Image(systemName: "chevron.left")
                                        .font(.system(size: 12, weight: .semibold))
                                    Text("Home")
                                        .font(.system(size: 12, weight: .medium))
                                }
                                .foregroundColor(.blue)
                            }

                            Text(pageTitle.isEmpty ? "TxSolve" : pageTitle)
                                .font(.system(size: 12, weight: .semibold))
                                .lineLimit(1)
                                .truncationMode(.tail)
                                .frame(maxWidth: .infinity, alignment: .center)

                            Color.clear
                                .frame(width: 44, height: 1)
                        }
                        .padding(.horizontal, 8)
                        .frame(height: 26)
                        .background(Color(.systemGray6))

                        FullCapabilityWebView(url: url, title: $pageTitle)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .frame(width: proxy.size.width + proxy.safeAreaInsets.leading + proxy.safeAreaInsets.trailing,
                           height: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom)
                    .edgesIgnoringSafeArea(.all)
                } else {
                    VStack(spacing: 16) {
                        Text("TxSolve")
                            .font(.system(size: 28, weight: .bold))
                            .padding(.bottom, 4)

                        Button(action: {
                            activeURL = stockRoIURL
                        }) {
                            Text("StockRoI")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.blue)
                                .cornerRadius(12)
                        }

                        Button(action: {
                            activeURL = deepPocketURL
                        }) {
                            Text("DeepPocket")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.green)
                                .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal, 24)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .edgesIgnoringSafeArea(.all)
        .statusBar(hidden: false)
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
        webView.scrollView.contentInsetAdjustmentBehavior = .never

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
