import Observation

private struct Burst {
    let origin: String?
}

@MainActor @Observable public final class CountRollCoordinator {
    public private(set) var presentation: CountRollPresentation?
    @ObservationIgnored var running: Task<Void, Never>?
    @ObservationIgnored private var burst: Burst?
    @ObservationIgnored private let pause: (Duration) async throws -> Void
    @ObservationIgnored private let isMotionReduced: () -> Bool

    public init(pause: @escaping (Duration) async throws -> Void, isMotionReduced: @escaping () -> Bool) {
        self.pause = pause
        self.isMotionReduced = isMotionReduced
    }

    public func roll(from previous: String?, to next: String?) {
        let current = currentBurst(startingAt: previous)
        running?.cancel()
        running = nil
        guard CountRoll.isRolling(from: current.origin, to: next) else {
            end()
            return
        }
        burst = current
        let outgoing = CountRoll.text(of: current.origin)
        let incoming = CountRoll.text(of: next)
        presentation = CountRollPresentation(outgoing: outgoing, incoming: incoming, frame: .holding)
        let direction = CountRoll.direction(from: current.origin, to: next)
        running = Task { [weak self] in
            await self?.play(direction: direction, outgoing: outgoing, incoming: incoming)
        }
    }

    public func end() {
        running?.cancel()
        running = nil
        burst = nil
        presentation = nil
    }

    private func currentBurst(startingAt previous: String?) -> Burst {
        guard let burst else { return Burst(origin: previous) }
        return burst
    }

    private func play(direction: CountDirection, outgoing: String, incoming: String) async {
        let frames = CountRoll.frames(direction: direction, isMotionReduced: isMotionReduced())
        do {
            try await pause(CountRoll.coalescingWindow)
            for frame in frames {
                presentation = CountRollPresentation(outgoing: outgoing, incoming: incoming, frame: frame)
                try await pause(frame.duration)
                try Task.checkCancellation()
            }
        } catch {
            return
        }
        end()
    }
}
