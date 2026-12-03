import Foundation
import Testing
@testable import TodzKit

private func crossing(_ number: Int) -> OverdueCrossing {
    let key = OverdueKey(
        taskKey: TaskKey(projectIdentifier: "p1", number: number),
        dueDate: CalendarDate(year: 2026, month: 12, day: 3),
        dueTime: WallTime(hour: 14, minute: 30)
    )
    return OverdueCrossing(key: key, task: RibbonTask(number: number, title: "Review PR"), crossesAt: fixedInstant)
}

@Suite struct OverdueMomentTests {
    @Test func oneCrossingIsTheTaskAndSeveralAreABatch() {
        #expect(OverdueMoment.of([crossing(12)]) == .task(RibbonTask(number: 12, title: "Review PR")))
        #expect(OverdueMoment.of([crossing(12), crossing(13), crossing(14)]) == .batch(count: 3))
        #expect(OverdueMoment.of([]) == nil)
    }
}
