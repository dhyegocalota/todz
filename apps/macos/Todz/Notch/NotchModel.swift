import Observation
import TodzKit

@MainActor @Observable final class NotchModel {
    var stage = NotchStage.collapsed
    var frames: NotchFrames?
}
