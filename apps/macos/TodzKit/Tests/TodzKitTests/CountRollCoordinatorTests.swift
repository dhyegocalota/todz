import Testing
@testable import TodzKit

@MainActor private struct RollBench {
    let pauses = HeldPause()
    let coordinator: CountRollCoordinator

    init(isMotionReduced: Bool = false) {
        let pauses = pauses
        coordinator = CountRollCoordinator(pause: { try await pauses.pause($0) }, isMotionReduced: { isMotionReduced })
    }

    func passTheCoalescingWindow(startedPauses: Int = 1) async {
        await pauses.started(count: startedPauses)
        pauses.release()
    }

    func playAll(frameCount: Int, after startedPauses: Int = 1) async {
        await passTheCoalescingWindow(startedPauses: startedPauses)
        await pauses.started(count: startedPauses + 1)
        for index in 1..<frameCount {
            pauses.release()
            await pauses.started(count: startedPauses + index + 1)
        }
        pauses.release()
        await coordinator.running?.value
    }
}

@MainActor @Suite struct CountRollCoordinatorTests {
    @Test func aChangeWaitsOutTheCoalescingWindowThenPlaysEveryFrameAndEnds() async {
        let bench = RollBench()
        let frames = CountRoll.frames(direction: .up, isMotionReduced: false)
        bench.coordinator.roll(from: "3", to: "4")
        await bench.pauses.started(count: 1)
        #expect(bench.pauses.durations == [CountRoll.coalescingWindow])
        #expect(bench.coordinator.presentation == CountRollPresentation(outgoing: "3", incoming: "4", frame: .holding))
        await bench.passTheCoalescingWindow()
        await bench.pauses.started(count: 2)
        #expect(bench.coordinator.presentation == CountRollPresentation(outgoing: "3", incoming: "4", frame: frames[0]))
        await bench.playAll(frameCount: frames.count)
        #expect(bench.pauses.durations == [CountRoll.coalescingWindow] + frames.map(\.duration))
        #expect(bench.coordinator.presentation == nil)
    }

    @Test func aDecreaseRollsDownward() async {
        let bench = RollBench()
        let frames = CountRoll.frames(direction: .down, isMotionReduced: false)
        bench.coordinator.roll(from: "5", to: "4")
        await bench.passTheCoalescingWindow()
        await bench.pauses.started(count: 2)
        #expect(bench.coordinator.presentation == CountRollPresentation(outgoing: "5", incoming: "4", frame: frames[0]))
    }

    @Test func aCountThatAppearsOrDisappearsRollsFromOrToNothing() async {
        let bench = RollBench()
        let frames = CountRoll.frames(direction: .up, isMotionReduced: false)
        bench.coordinator.roll(from: nil, to: "1")
        await bench.passTheCoalescingWindow()
        await bench.pauses.started(count: 2)
        #expect(bench.coordinator.presentation == CountRollPresentation(outgoing: "", incoming: "1", frame: frames[0]))
    }

    @Test func nothingChangingPlaysNothing() {
        let bench = RollBench()
        bench.coordinator.roll(from: nil, to: nil)
        bench.coordinator.roll(from: "4", to: "4")
        #expect(bench.coordinator.presentation == nil)
        #expect(bench.pauses.durations.isEmpty)
    }

    @Test func aBurstOfChangesCoalescesIntoOneRollToTheFinalNumber() async {
        let bench = RollBench()
        let frames = CountRoll.frames(direction: .up, isMotionReduced: false)
        bench.coordinator.roll(from: "3", to: "4")
        await bench.pauses.started(count: 1)
        bench.coordinator.roll(from: "4", to: "5")
        await bench.pauses.started(count: 2)
        bench.coordinator.roll(from: "5", to: "8")
        await bench.pauses.started(count: 3)
        await bench.passTheCoalescingWindow(startedPauses: 3)
        await bench.pauses.started(count: 4)
        #expect(bench.coordinator.presentation == CountRollPresentation(outgoing: "3", incoming: "8", frame: frames[0]))
        #expect(bench.pauses.durations.count == 4)
    }

    @Test func aBurstThatCameBackToWhereItStartedPlaysNothing() async {
        let bench = RollBench()
        bench.coordinator.roll(from: "3", to: "4")
        await bench.pauses.started(count: 1)
        bench.coordinator.roll(from: "4", to: "3")
        #expect(bench.coordinator.presentation == nil)
        #expect(bench.pauses.durations.count == 1)
    }

    @Test func aBurstTurningDownwardRollsDownwardFromWhereItStarted() async {
        let bench = RollBench()
        let frames = CountRoll.frames(direction: .down, isMotionReduced: false)
        bench.coordinator.roll(from: "5", to: "6")
        await bench.pauses.started(count: 1)
        bench.coordinator.roll(from: "6", to: "2")
        await bench.pauses.started(count: 2)
        await bench.passTheCoalescingWindow(startedPauses: 2)
        await bench.pauses.started(count: 3)
        #expect(bench.coordinator.presentation == CountRollPresentation(outgoing: "5", incoming: "2", frame: frames[0]))
    }

    @Test func aChangeAfterTheRollEndedStartsAFreshBurst() async {
        let bench = RollBench()
        let frames = CountRoll.frames(direction: .up, isMotionReduced: false)
        bench.coordinator.roll(from: "3", to: "4")
        await bench.playAll(frameCount: frames.count)
        bench.coordinator.roll(from: "4", to: "5")
        let startedBefore = bench.pauses.durations.count
        await bench.pauses.started(count: startedBefore + 1)
        await bench.passTheCoalescingWindow(startedPauses: startedBefore + 1)
        await bench.pauses.started(count: startedBefore + 2)
        #expect(bench.coordinator.presentation == CountRollPresentation(outgoing: "4", incoming: "5", frame: frames[0]))
    }

    @Test func reduceMotionPlaysTheCrossfadeFrames() async {
        let bench = RollBench(isMotionReduced: true)
        let frames = CountRoll.frames(direction: .up, isMotionReduced: true)
        bench.coordinator.roll(from: "3", to: "4")
        await bench.passTheCoalescingWindow()
        await bench.pauses.started(count: 2)
        #expect(bench.coordinator.presentation?.frame == frames[0])
        await bench.playAll(frameCount: frames.count)
        #expect(bench.coordinator.presentation == nil)
    }

    @Test func endingStopsTheRollAtOnce() async {
        let bench = RollBench()
        bench.coordinator.roll(from: "3", to: "4")
        await bench.passTheCoalescingWindow()
        await bench.pauses.started(count: 2)
        bench.coordinator.end()
        #expect(bench.coordinator.presentation == nil)
    }
}
