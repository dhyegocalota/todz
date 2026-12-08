import Testing
@testable import TodzKit

@Suite struct UpdateWindowTests {
    @Test(arguments: ["SUUpdateAlert", "SUStatusController", "SUUpdatePermissionPrompt"])
    func everySparkleUpdateWindowIsKeptInFront(controllerClassName: String) {
        #expect(UpdateWindow.isUpdateWindow(controllerClassName: controllerClassName))
    }

    @Test(arguments: [Optional("NSWindowController"), Optional("SettingsWindowController"), nil])
    func anyOtherWindowIsLeftWhereItIs(controllerClassName: String?) {
        #expect(!UpdateWindow.isUpdateWindow(controllerClassName: controllerClassName))
    }
}
