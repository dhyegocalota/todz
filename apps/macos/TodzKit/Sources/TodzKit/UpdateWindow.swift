public enum UpdateWindow {
    public static let controllerClassNames: Set<String> = ["SUUpdateAlert", "SUStatusController", "SUUpdatePermissionPrompt"]

    // NB ADR 0153: an update window floats above every other window from the moment it opens until the update session ends.
    public static func isUpdateWindow(controllerClassName: String?) -> Bool {
        guard let controllerClassName else { return false }
        return controllerClassNames.contains(controllerClassName)
    }
}
