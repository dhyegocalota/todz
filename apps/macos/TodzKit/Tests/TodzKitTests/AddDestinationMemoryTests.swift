import Foundation
import Testing
@testable import TodzKit

@Suite struct AddDestinationMemoryTests {
    private func freshDefaults() throws -> UserDefaults {
        try #require(UserDefaults(suiteName: TestDomains.shared.newName()))
    }

    @Test func nothingIsRememberedAtFirst() throws {
        let memory = AddDestinationMemory(defaults: try freshDefaults())
        #expect(AddSurface.allCases.allSatisfy { memory.remembered(for: $0) == nil })
    }

    @Test func eachSurfaceRemembersItsOwnProject() throws {
        let memory = AddDestinationMemory(defaults: try freshDefaults())
        memory.remember(projectIdentifier: "acme-inbox", for: .menuBar)
        memory.remember(projectIdentifier: "beta-plan", for: .mainWindow)
        #expect(memory.remembered(for: .menuBar) == "acme-inbox")
        #expect(memory.remembered(for: .mainWindow) == "beta-plan")
    }

    @Test func theLastChoiceReplacesTheEarlierOne() throws {
        let memory = AddDestinationMemory(defaults: try freshDefaults())
        memory.remember(projectIdentifier: "acme-inbox", for: .menuBar)
        memory.remember(projectIdentifier: "beta-inbox", for: .menuBar)
        #expect(memory.remembered(for: .menuBar) == "beta-inbox")
    }

    @Test func aNewInstanceOnTheSameDefaultsStillRemembers() throws {
        let stored = try freshDefaults()
        AddDestinationMemory(defaults: stored).remember(projectIdentifier: "acme-plan", for: .mainWindow)
        #expect(AddDestinationMemory(defaults: stored).remembered(for: .mainWindow) == "acme-plan")
    }
}
