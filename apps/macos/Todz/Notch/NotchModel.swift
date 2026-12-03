import CoreGraphics
import Observation
import TodzKit

@MainActor @Observable final class NotchModel {
    var stage = NotchStage.collapsed
    var frames: NotchFrames?
    var ears: NotchEars?
    var notchWidth: CGFloat?
    var contentHeight: CGFloat?
    var announcement: NotchAnnouncement?
    @ObservationIgnored private let readOverdueCount: () -> Int

    init(overdueCount: @escaping () -> Int) {
        readOverdueCount = overdueCount
    }

    var showsEars: Bool {
        ears != nil
    }

    var overdueCount: Int {
        readOverdueCount()
    }

    var displayFrames: NotchFrames? {
        guard let frames, let contentHeight else { return frames }
        return frames.hugging(contentHeight: contentHeight)
    }
}
