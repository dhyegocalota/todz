import Foundation
import Testing

@Suite struct TestDomainsTests {
    @Test func everyTestDomainIsNamedUnderTheTestsPrefix() {
        #expect(TestDomains.shared.newName().hasPrefix("dev.todz.tests."))
    }

    @Test func removingATestDomainLeavesNoFileInPreferences() throws {
        let name = TestDomains.shared.newName()
        let file = testDomainFile(named: name)
        try PropertyListSerialization.data(fromPropertyList: ["written": true], format: .binary, options: 0).write(to: file)
        removeTestDomain(named: name)
        #expect(!FileManager.default.fileExists(atPath: file.path))
    }
}
