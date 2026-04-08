import SwiftUI
import WebKit

class WebCoordinator: NSObject, WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        // Strip iPhone frame, hide fake status bar & dynamic island, fill viewport
        let js = """
        (function() {
            // Expand iphone container to fill full screen
            var frame = document.querySelector('.iphone');
            if (frame) {
                frame.style.cssText += [
                    'width:100vw!important',
                    'height:100dvh!important',
                    'border-radius:0!important',
                    'box-shadow:none!important',
                    'position:fixed!important',
                    'top:0!important',
                    'left:0!important'
                ].join(';');
            }
            // Body fills screen, no centering
            document.body.style.cssText = [
                'background:black',
                'margin:0',
                'padding:0',
                'display:block',
                'min-height:100dvh',
                'overflow:hidden'
            ].join(';');
            // Hide simulated status bar & dynamic island (real iOS provides these)
            ['status-bar','dynamic-island'].forEach(function(cls) {
                var el = document.querySelector('.' + cls);
                if (el) el.style.display = 'none';
            });
        })();
        """
        webView.evaluateJavaScript(js, completionHandler: nil)
    }
}

struct NewsWebView: UIViewRepresentable {
    func makeCoordinator() -> WebCoordinator { WebCoordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        let wv = WKWebView(frame: .zero, configuration: config)
        wv.scrollView.isScrollEnabled = false
        wv.scrollView.contentInsetAdjustmentBehavior = .never
        wv.isOpaque = false
        wv.backgroundColor = .black
        wv.navigationDelegate = context.coordinator
        if let url = Bundle.main.url(forResource: "news-card", withExtension: "html") {
            wv.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return wv
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

struct ContentView: View {
    var body: some View {
        NewsWebView()
            .ignoresSafeArea()
            .background(Color.black)
    }
}
