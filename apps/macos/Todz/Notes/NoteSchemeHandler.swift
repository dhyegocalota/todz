import Foundation
import TodzKit
import WebKit

@MainActor final class NoteSchemeHandler: NSObject, WKURLSchemeHandler {
    func webView(_ webView: WKWebView, start task: any WKURLSchemeTask) {
        guard let url = task.request.url, let asset = NoteAsset(rawValue: url.lastPathComponent) else {
            task.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        guard let file = Bundle.main.url(forResource: asset.rawValue, withExtension: nil) else {
            task.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        do {
            let contents = try Data(contentsOf: file)
            task.didReceive(URLResponse(url: url, mimeType: asset.mediaType, expectedContentLength: contents.count, textEncodingName: nil))
            task.didReceive(contents)
            task.didFinish()
        } catch {
            task.didFailWithError(error)
        }
    }

    func webView(_ webView: WKWebView, stop task: any WKURLSchemeTask) {}
}
