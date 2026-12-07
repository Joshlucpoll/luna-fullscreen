import SwiftUI
import WebKit

@main
struct LunaFullscreenApp: App {
    @Environment(\.scenePhase) private var phase
    var body: some Scene {
        WindowGroup {
            LunaWebView(url: URL(string: "https://luna.amazon.com")!)
                .ignoresSafeArea()
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden) // auto-hide the home indicator
        }
        // Playing with a Bluetooth controller never touches the screen, so stop auto-lock while open.
        .onChange(of: phase) { _, p in UIApplication.shared.isIdleTimerDisabled = p == .active }
    }
}

struct LunaWebView: UIViewRepresentable {
    let url: URL

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        // Luna may reject browsers it doesn't recognise, so present as iPad Safari.
        config.applicationNameForUserAgent = "Version/27.0 Safari/605.1.15"
        // Luna only lets games start from an installed PWA; make the page believe it is one.
        config.userContentController.addUserScript(
            WKUserScript(source: pwaSpoof, injectionTime: .atDocumentStart, forMainFrameOnly: false))

        let view = WKWebView(frame: .zero, configuration: config)
        view.uiDelegate = context.coordinator
        view.allowsBackForwardNavigationGestures = true
        view.scrollView.contentInsetAdjustmentBehavior = .never
        view.isInspectable = true // debug from Safari > Develop on the Mac
        view.load(URLRequest(url: url))
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKUIDelegate {
        // Open pop-ups (e.g. Amazon sign-in) in the same view; WKWebView drops them otherwise.
        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                     for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            // Only real new-window links; a scripted blank popup must not replace the Luna session.
            if navigationAction.targetFrame == nil, let scheme = navigationAction.request.url?.scheme?.lowercased(),
               scheme == "https" || scheme == "http" {
                webView.load(navigationAction.request)
            }
            return nil
        }
    }
}

/// Reports "installed PWA" to page scripts: `navigator.standalone` is true and
/// `(display-mode: standalone)` matches, while browser/fullscreen/minimal-ui don't.
let pwaSpoof = #"""
(() => {
  Object.defineProperty(Navigator.prototype, 'standalone', { get: () => true, configurable: true });
  const realMatchMedia = window.matchMedia.bind(window);
  window.matchMedia = (query) => realMatchMedia(String(query).replace(
    /\(\s*display-mode\s*:\s*([a-z-]+)\s*\)/gi,
    // Stand-ins that stay valid inside compound queries; the false one can't match even in a 0x0 iframe.
    (_, mode) => mode.toLowerCase() === 'standalone' ? '(min-width: 0px)' : '(min-height: 1px) and (max-height: 0px)'));
})();
"""#
