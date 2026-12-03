import Foundation
import Testing
@testable import TodzKit

private let dayOne = CalendarDate(year: 2026, month: 12, day: 1)
private let dayTwo = CalendarDate(year: 2026, month: 12, day: 2)
private let dayThree = CalendarDate(year: 2026, month: 12, day: 3)

private func key(_ number: Int, on day: CalendarDate) -> OverdueKey {
    OverdueKey(taskKey: TaskKey(projectIdentifier: "p1", number: number), dueDate: day, dueTime: WallTime(hour: 14, minute: 30))
}

@Suite struct OverdueFlagPreferenceTests {
    @Test func theFlagIsOnByDefault() throws {
        let domain = try EmptyDomain()
        OverdueFlagPreference.registerDefaults(in: domain.defaults)
        #expect(OverdueFlagPreference.isOnStorageKey == "flagsOverdueTasks")
        #expect(OverdueFlagPreference.isOnByDefault)
        #expect(OverdueFlagPreference(defaults: domain.defaults, domainName: domain.name).isOn)
        #expect(domain.defaults.object(forKey: OverdueFlagPreference.isOnStorageKey) as? Bool == true)
    }

    @Test func aFlagReadWithNothingRegisteredIsStillOn() throws {
        let domain = try EmptyDomain()
        #expect(OverdueFlagPreference(defaults: domain.defaults, domainName: domain.name).isOn)
    }

    @Test func aStoredFalseReadsOff() throws {
        let domain = try EmptyDomain()
        domain.defaults.set(false, forKey: OverdueFlagPreference.isOnStorageKey)
        #expect(!OverdueFlagPreference(defaults: domain.defaults, domainName: domain.name).isOn)
    }

    @Test func aMarkedKeyIsRemembered() throws {
        let domain = try EmptyDomain()
        OverdueFlagPreference(defaults: domain.defaults, domainName: domain.name).markAnnounced([key(12, on: dayThree)], today: dayThree)
        let reopened = OverdueFlagPreference(defaults: domain.defaults, domainName: domain.name)
        #expect(reopened.announced == ["overdue.p1.12.2026-12-03T14:30"])
    }

    @Test func keysOlderThanYesterdayArePruned() throws {
        let domain = try EmptyDomain()
        let preference = OverdueFlagPreference(defaults: domain.defaults, domainName: domain.name)
        preference.markAnnounced([key(1, on: dayOne), key(2, on: dayTwo), key(3, on: dayThree)], today: dayThree)
        preference.markAnnounced([key(4, on: dayThree)], today: dayThree)
        #expect(preference.announced == ["overdue.p1.2.2026-12-02T14:30", "overdue.p1.3.2026-12-03T14:30", "overdue.p1.4.2026-12-03T14:30"])
    }

    @Test func aStoredValueThatIsNotADictionaryReadsAsEmptyAndIsOverwritten() throws {
        let domain = try EmptyDomain()
        domain.defaults.set("garbage", forKey: OverdueFlagPreference.announcedStorageKey)
        let preference = OverdueFlagPreference(defaults: domain.defaults, domainName: domain.name)
        #expect(preference.announced == [])
        preference.markAnnounced([key(12, on: dayThree)], today: dayThree)
        #expect(preference.announced == ["overdue.p1.12.2026-12-03T14:30"])
    }
}
