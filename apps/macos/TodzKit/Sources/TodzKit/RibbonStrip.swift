import AppKit

public struct RibbonStrip {
    public let image: NSImage
    public let textWidth: Double

    public init(image: NSImage, textWidth: Double) {
        self.image = image
        self.textWidth = textWidth
    }

    public var textOrigin: Double {
        image.size.width - textWidth
    }
}
