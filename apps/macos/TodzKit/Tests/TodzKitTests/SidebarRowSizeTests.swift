import SwiftUI
import Testing
@testable import TodzKit

@Suite struct SidebarRowSizeTests {
    @Test func theSidebarGrowsOneStepAboveTheSystemSetting() {
        #expect(SidebarRowSize.comfortable(from: .small) == .medium)
        #expect(SidebarRowSize.comfortable(from: .medium) == .large)
    }

    @Test func aLargeSidebarStaysLarge() {
        #expect(SidebarRowSize.comfortable(from: .large) == .large)
    }

    @Test func aDefaultSizeIsTreatedAsMedium() {
        #expect(SidebarRowSize.comfortable(from: .default) == .large)
    }
}
