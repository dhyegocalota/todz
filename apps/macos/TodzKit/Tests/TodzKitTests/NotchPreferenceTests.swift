import Foundation
import Testing
@testable import TodzKit

@Suite struct NotchPreferenceTests {
    @Test func theStorageKeyIsTheOneTheSettingsRowWrites() {
        #expect(NotchPreference.isOnStorageKey == "showsNotchPopover")
    }

    @Test func theRegisteredDefaultIsOff() throws {
        let domain = try EmptyDomain()
        NotchPreference.registerDefaults(in: domain.defaults)
        #expect(!NotchPreference.isOnByDefault)
        #expect(!NotchPreference(defaults: domain.defaults, domainName: domain.name).isOn)
        #expect(domain.defaults.object(forKey: NotchPreference.isOnStorageKey) as? Bool == false)
    }

    @Test func aSetValueSurvivesANewPreferenceOverTheSameDomain() throws {
        let domain = try EmptyDomain()
        domain.defaults.set(true, forKey: NotchPreference.isOnStorageKey)
        #expect(NotchPreference(defaults: domain.defaults, domainName: domain.name).isOn)
    }

    @Test func theEarsAreOffByDefault() throws {
        let domain = try EmptyDomain()
        NotchPreference.registerDefaults(in: domain.defaults)
        #expect(NotchPreference.showsEarsStorageKey == "showsNotchGlance")
        #expect(!NotchPreference.showsEarsByDefault)
        #expect(!NotchPreference(defaults: domain.defaults, domainName: domain.name).showsEars)
        #expect(domain.defaults.object(forKey: NotchPreference.showsEarsStorageKey) as? Bool == false)
    }

    @Test func theEarsNeedTheNotchPopover() throws {
        let domain = try EmptyDomain()
        domain.defaults.set(true, forKey: NotchPreference.showsEarsStorageKey)
        domain.defaults.set(false, forKey: NotchPreference.isOnStorageKey)
        #expect(!NotchPreference(defaults: domain.defaults, domainName: domain.name).showsEars)
        domain.defaults.set(true, forKey: NotchPreference.isOnStorageKey)
        #expect(NotchPreference(defaults: domain.defaults, domainName: domain.name).showsEars)
    }

    @Test func aStoredValueThatIsNotABooleanReadsAsOff() throws {
        let domain = try EmptyDomain()
        domain.defaults.set("yes", forKey: NotchPreference.isOnStorageKey)
        #expect(!NotchPreference(defaults: domain.defaults, domainName: domain.name).isOn)
    }
}
