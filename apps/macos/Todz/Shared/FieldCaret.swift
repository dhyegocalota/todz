import AppKit

enum FieldCaret {
    @MainActor static var isInField: Bool {
        NSApp.keyWindow?.firstResponder is NSText
    }

    @MainActor static func moveToEnd() {
        guard let editor = NSApp.keyWindow?.firstResponder as? NSTextView else { return }
        editor.moveToEndOfDocument(nil)
    }
}
