import Testing
@testable import TodzKit

private let ceilingMilliseconds = Double(MotionTiming.ceilingMilliseconds)
private let animationBudgetMilliseconds = 600.0
private let frameDuration = Duration.seconds(1) / RibbonMotion.framesPerSecond
private let rolledUp = CountRoll.frames(direction: .up, isMotionReduced: false)
private let rolledDown = CountRoll.frames(direction: .down, isMotionReduced: false)
private let crossfaded = CountRoll.frames(direction: .up, isMotionReduced: true)

private func milliseconds(_ frames: [CountRollFrame]) -> Double {
    frames.reduce(.zero) { $0 + $1.duration } / .milliseconds(1)
}

private func frameCount(of token: MotionToken) -> Int {
    token.durationMilliseconds * RibbonMotion.framesPerSecond / Int(millisecondsPerSecond)
}

@Suite struct CountRollTests {
    @Test func theRollFitsTheMotionCeiling() {
        #expect(milliseconds(rolledUp) <= ceilingMilliseconds)
        #expect(milliseconds(rolledDown) <= ceilingMilliseconds)
        #expect(milliseconds(crossfaded) <= ceilingMilliseconds)
    }

    @Test func theWholeAnimationWithItsCoalescingWindowTakesUnderSixHundredMilliseconds() {
        let window = CountRoll.coalescingWindow / .milliseconds(1)
        #expect(window + milliseconds(rolledUp) < animationBudgetMilliseconds)
    }

    @Test func theRollPlaysAtTheRibbonFrameRate() {
        #expect(rolledUp.allSatisfy { $0.duration == frameDuration })
        #expect(crossfaded.allSatisfy { $0.duration == frameDuration })
    }

    @Test func theRollTakesTheBloomTokenAndTheCrossfadeTakesTheCrossfadeToken() {
        #expect(rolledUp.count == frameCount(of: .bloom))
        #expect(crossfaded.count == frameCount(of: .crossfade))
    }

    @Test func reduceMotionIsDecidedByTheMotionRule() {
        #expect(crossfaded.count == frameCount(of: MotionRule.token(.bloom, isReduceMotionOn: true)))
    }

    @Test func anIncreaseEndsWithTheOutgoingCountRisenAwayAndTheIncomingCountAtRest() {
        let expected = CountRollFrame(outgoingRise: CountRoll.rise, outgoingOpacity: 0, incomingRise: 0, incomingOpacity: 1, pulse: 0, duration: frameDuration)
        #expect(rolledUp.last == expected)
    }

    @Test func aDecreaseEndsWithTheOutgoingCountSunkAwayAndTheIncomingCountAtRest() {
        let expected = CountRollFrame(outgoingRise: -CountRoll.rise, outgoingOpacity: 0, incomingRise: 0, incomingOpacity: 1, pulse: 0, duration: frameDuration)
        #expect(rolledDown.last == expected)
    }

    @Test func anIncreaseRollsUpwardAndADecreaseRollsDownward() {
        #expect(rolledUp.map(\.outgoingRise) == rolledUp.map(\.outgoingRise).sorted())
        #expect(rolledUp.allSatisfy { $0.outgoingRise >= 0 && $0.incomingRise <= 0 })
        #expect(rolledDown.map(\.outgoingRise) == rolledDown.map(\.outgoingRise).sorted(by: >))
        #expect(rolledDown.allSatisfy { $0.outgoingRise <= 0 && $0.incomingRise >= 0 })
    }

    @Test func theOutgoingCountFadesWhileTheIncomingCountAppears() {
        #expect(rolledUp.map(\.outgoingOpacity) == rolledUp.map(\.outgoingOpacity).sorted(by: >))
        #expect(rolledUp.map(\.incomingOpacity) == rolledUp.map(\.incomingOpacity).sorted())
        #expect(rolledUp.first.map { $0.incomingRise < 0 && $0.outgoingOpacity > 0 } == true)
        #expect(rolledDown.first.map { $0.incomingRise > 0 && $0.outgoingOpacity > 0 } == true)
    }

    @Test func theAccentPulseRisesToItsPeakAndFallsBackToNothingInBothDirections() {
        for frames in [rolledUp, rolledDown] {
            let pulses = frames.map(\.pulse)
            let peak = pulses.enumerated().max { $0.element < $1.element }?.offset
            #expect(pulses.allSatisfy { (0 ... 1).contains($0) })
            #expect(pulses.last == 0)
            #expect(pulses.max().map { $0 > 0.9 } == true)
            #expect(peak.map { $0 > 0 && $0 < pulses.count - 1 } == true)
        }
    }

    @Test func reduceMotionNeverMovesTheCountAndNeverPulses() {
        #expect(crossfaded.allSatisfy { $0.outgoingRise == 0 && $0.incomingRise == 0 && $0.pulse == 0 })
    }

    @Test func reduceMotionCrossfadesTheTwoCounts() {
        #expect(crossfaded.map(\.incomingOpacity) == crossfaded.map(\.incomingOpacity).sorted())
        #expect(crossfaded.map(\.outgoingOpacity) == crossfaded.map { 1 - $0.incomingOpacity })
        #expect(crossfaded.last?.incomingOpacity == 1)
    }

    @Test func aCountRollsBetweenAnyTwoDifferentCountsIncludingNoCount() {
        #expect(CountRoll.isRolling(from: "3", to: "4"))
        #expect(CountRoll.isRolling(from: "99+", to: "99"))
        #expect(CountRoll.isRolling(from: nil, to: "1"))
        #expect(CountRoll.isRolling(from: "1", to: nil))
        #expect(!CountRoll.isRolling(from: "3", to: "3"))
        #expect(!CountRoll.isRolling(from: nil, to: nil))
    }

    @Test func theDirectionComparesTheCountsAndReadsNoCountAsZero() {
        #expect(CountRoll.direction(from: "3", to: "4") == .up)
        #expect(CountRoll.direction(from: "12", to: "9") == .down)
        #expect(CountRoll.direction(from: nil, to: "1") == .up)
        #expect(CountRoll.direction(from: "1", to: nil) == .down)
        #expect(CountRoll.direction(from: "99", to: "99+") == .up)
        #expect(CountRoll.direction(from: "99+", to: "99") == .down)
        #expect(CountRoll.direction(from: "3", to: "3") == .unchanged)
    }
}
