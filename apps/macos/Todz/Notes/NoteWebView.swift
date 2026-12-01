import AppKit
import TodzKit
import WebKit

private let drawsBackgroundKey = "drawsBackground"

final class NoteWebView: WKWebView {
    init(coordinator: NotePageCoordinator) {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        configuration.setURLSchemeHandler(NoteSchemeHandler(), forURLScheme: NoteAsset.scheme)
        configuration.userContentController.add(coordinator, name: NotePage.heightMessage)
        configuration.preferences.javaScriptCanOpenWindowsAutomatically = false
        configuration.preferences.isElementFullscreenEnabled = false
        configuration.allowsAirPlayForMediaPlayback = false
        super.init(frame: .zero, configuration: configuration)
        navigationDelegate = coordinator
        allowsBackForwardNavigationGestures = false
        allowsMagnification = false
        allowsLinkPreview = false
        setValue(false, forKey: drawsBackgroundKey)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("NoteWebView is never decoded")
    }

    override func scrollWheel(with event: NSEvent) {
        nextResponder?.scrollWheel(with: event)
    }

    func stopReporting() {
        configuration.userContentController.removeScriptMessageHandler(forName: NotePage.heightMessage)
    }
}
