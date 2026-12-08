import Sparkle
import TodzKit

final class UpdateReminders: NSObject, SPUStandardUserDriverDelegate {
    private let windowFront: UpdateWindowFront

    init(windowFront: UpdateWindowFront) {
        self.windowFront = windowFront
    }

    var supportsGentleScheduledUpdateReminders: Bool { true }

    func standardUserDriverShouldHandleShowingScheduledUpdate(_ update: SUAppcastItem, andInImmediateFocus immediateFocus: Bool) -> Bool {
        ScheduledUpdateReminder.showsNow(inImmediateFocus: immediateFocus)
    }

    func standardUserDriverWillHandleShowingUpdate(_ handleShowingUpdate: Bool, forUpdate update: SUAppcastItem, state: SPUUserUpdateState) {
        guard handleShowingUpdate else { return }
        beginWindowFront()
    }

    func standardUserDriverWillShowModalAlert() {
        beginWindowFront()
    }

    func standardUserDriverWillFinishUpdateSession() {
        let windowFront = windowFront
        MainActor.assumeIsolated { windowFront.end() }
    }

    private func beginWindowFront() {
        let windowFront = windowFront
        MainActor.assumeIsolated { windowFront.begin() }
    }
}
