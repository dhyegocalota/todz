import AppKit

enum FieldCaret {
    @MainActor static func moveToEnd() {
        guard let editor = NSApp.keyWindow?.firstResponder as? NSTextView else { return }
        editor.moveToEndOfDocument(nil)
    }
}
