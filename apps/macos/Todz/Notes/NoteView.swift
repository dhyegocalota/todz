import SwiftUI
import TodzKit

struct NoteView: View {
    let markdown: String
    @State private var height: CGFloat = .zero

    var body: some View {
        NotePageView(page: NotePage.html(markdown: markdown), height: $height)
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .accessibilityLabel(InspectorCopy.notes)
    }
}

private struct NotePageView: NSViewRepresentable {
    let page: String
    @Binding var height: CGFloat

    func makeCoordinator() -> NotePageCoordinator {
        NotePageCoordinator(height: $height)
    }

    func makeNSView(context: Context) -> NoteWebView {
        let webView = NoteWebView(coordinator: context.coordinator)
        context.coordinator.load(page, in: webView)
        return webView
    }

    func updateNSView(_ webView: NoteWebView, context: Context) {
        context.coordinator.height = $height
        guard page != context.coordinator.loadedPage else { return }
        context.coordinator.load(page, in: webView)
    }

    static func dismantleNSView(_ webView: NoteWebView, coordinator: NotePageCoordinator) {
        webView.stopReporting()
    }
}
