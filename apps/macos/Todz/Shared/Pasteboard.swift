import AppKit

private let markdownType = "net.daringfireball.markdown"

enum Pasteboard {
    static func copy(text: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }

    static func copy(markdown: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(markdown, forType: .string)
        pasteboard.setString(markdown, forType: NSPasteboard.PasteboardType(markdownType))
    }

    static func itemProvider(markdown: String) -> NSItemProvider {
        let provider = NSItemProvider(object: markdown as NSString)
        provider.registerDataRepresentation(forTypeIdentifier: markdownType, visibility: .all) { deliver in
            deliver(Data(markdown.utf8), nil)
            return nil
        }
        return provider
    }
}
