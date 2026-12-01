import Foundation
import Testing
@testable import TodzKit

@Suite struct WeekAheadPreferenceTests {
    @Test func theStripIsCollapsedByDefault() {
        #expect(!WeekAheadPreference.isExpandedByDefault)
    }

    @Test func aRegisteredDefaultReadsCollapsedForAFreshDefaultsStore() throws {
        let defaults = try emptyDefaults()
        WeekAheadPreference.registerDefault(in: defaults)
        #expect(!defaults.bool(forKey: WeekAheadPreference.storageKey))
    }

    @Test func theOwnersChoiceSurvivesARegisteredDefault() throws {
        let defaults = try emptyDefaults()
        defaults.set(true, forKey: WeekAheadPreference.storageKey)
        WeekAheadPreference.registerDefault(in: defaults)
        #expect(defaults.bool(forKey: WeekAheadPreference.storageKey))
    }
}
