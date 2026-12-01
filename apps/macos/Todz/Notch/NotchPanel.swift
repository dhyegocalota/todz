import AppKit
import SwiftUI

private let halfDivisor: CGFloat = 2

final class NotchPanel: NSPanel {
    var isKeyAllowed = false
    var onEscape: (() -> Void)?

    override var canBecomeKey: Bool {
        isKeyAllowed
    }

    override var canBecomeMain: Bool {
        false
    }

    override func cancelOperation(_ sender: Any?) {
        onEscape?()
    }

    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect {
        frameRect
    }
}

final class NotchHostingView: NSHostingView<NotchRoot> {
    var onPointer: ((Bool) -> Void)?
    var shapeSize = CGSize.zero {
        didSet { updateTrackingAreas() }
    }
    private var pointerArea: NSTrackingArea?

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        pointerArea.map(removeTrackingArea)
        let area = NSTrackingArea(rect: shapeRect, options: [.mouseEnteredAndExited, .activeAlways], owner: self)
        addTrackingArea(area)
        pointerArea = area
    }

    override func mouseEntered(with event: NSEvent) {
        onPointer?(true)
    }

    override func mouseExited(with event: NSEvent) {
        onPointer?(false)
    }

    private var shapeRect: CGRect {
        CGRect(x: (bounds.width - shapeSize.width) / halfDivisor, y: isFlipped ? 0 : bounds.height - shapeSize.height, width: shapeSize.width, height: shapeSize.height)
    }
}
