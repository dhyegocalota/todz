import Observation
import SwiftUI
import TodzKit

@MainActor @Observable final class MenuBarRibbonStripCache {
    @ObservationIgnored private var held: (content: RibbonContent, isMotionReduced: Bool, isContrastIncreased: Bool, strip: RibbonStrip)?

    func strip(content: RibbonContent, isMotionReduced: Bool, isContrastIncreased: Bool) -> RibbonStrip {
        if let held, held.content == content, held.isMotionReduced == isMotionReduced, held.isContrastIncreased == isContrastIncreased { return held.strip }
        let strip = MenuBarRibbonImage.strip(content: content, isMotionReduced: isMotionReduced, isContrastIncreased: isContrastIncreased)
        held = (content, isMotionReduced, isContrastIncreased, strip)
        return strip
    }
}

struct MenuBarRibbonLabel: View, Equatable {
    let presentation: RibbonPresentation
    let displayScale: CGFloat
    let isContrastIncreased: Bool
    let strips: MenuBarRibbonStripCache

    var body: some View {
        let strip = strips.strip(content: presentation.content, isMotionReduced: presentation.isMotionReduced, isContrastIncreased: isContrastIncreased)
        Image(nsImage: MenuBarRibbonImage.frame(strip: strip, frame: presentation.frame, displayScale: displayScale, isContrastIncreased: isContrastIncreased))
    }

    nonisolated static func == (left: MenuBarRibbonLabel, right: MenuBarRibbonLabel) -> Bool {
        left.presentation == right.presentation && left.displayScale == right.displayScale && left.isContrastIncreased == right.isContrastIncreased
    }
}
