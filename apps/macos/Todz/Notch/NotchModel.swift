import CoreGraphics
import Observation
import TodzKit

@MainActor @Observable final class NotchModel {
    var stage = NotchStage.collapsed
    var frames: NotchFrames?
    var contentHeight: CGFloat?
    var announcement: ReminderAnnouncement?

    var displayFrames: NotchFrames? {
        guard let frames, let contentHeight else { return frames }
        return frames.hugging(contentHeight: contentHeight)
    }
}
