import AppKit
import SwiftUI
import TodzKit
import WebKit

@MainActor final class NotePageCoordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
    var height: Binding<CGFloat>
    private(set) var loadedPage: String?
    private var hasReloadedAfterCrash = false
    private let pageAddress = URL(string: NotePage.address)

    init(height: Binding<CGFloat>) {
        self.height = height
    }

    func load(_ page: String, in webView: WKWebView) {
        hasReloadedAfterCrash = false
        loadedPage = page
        webView.loadHTMLString(page, baseURL: pageAddress)
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == NotePage.heightMessage, let reported = message.body as? NSNumber else { return }
        height.wrappedValue = CGFloat(reported.doubleValue)
    }

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction) async -> WKNavigationActionPolicy {
        let isOwnPageLoad = navigationAction.navigationType == .other && navigationAction.request.url == pageAddress && navigationAction.targetFrame?.isMainFrame == true
        guard !isOwnPageLoad else { return .allow }
        guard navigationAction.navigationType == .linkActivated else { return .cancel }
        guard !isJumpWithinPage(navigationAction.request.url) else { return .allow }
        openOutside(navigationAction.request.url)
        return .cancel
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        guard !hasReloadedAfterCrash, let loadedPage else { return }
        load(loadedPage, in: webView)
        hasReloadedAfterCrash = true
    }

    private func isJumpWithinPage(_ url: URL?) -> Bool {
        guard let url, url.fragment != nil, var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return false }
        components.fragment = nil
        return components.url == pageAddress
    }

    private func openOutside(_ url: URL?) {
        guard let url, NoteLink.isOpenable(url) else { return }
        NSWorkspace.shared.open(url)
    }
}
