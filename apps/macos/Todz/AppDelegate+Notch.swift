import SwiftUI
import TodzKit

extension AppDelegate {
    func makeNotch() -> NotchController {
        NotchController(
            preference: NotchPreference(defaults: .standard, domainName: AppConfiguration.defaultsDomain),
            appModel: model,
            windowState: windowState,
            menuBarPanel: panel,
            pause: { try await Task.sleep(for: $0) },
            overdueCount: { [self] in reminderAnnouncer.overdueCount },
            makeContent: { [self] contentPanel in
                AnyView(NotchContent(model: model, windowState: windowState, panel: contentPanel, dayClose: dayClose, morningGlance: morningGlance, ribbon: ribbon, updater: updater, languageModel: languageModel))
            }
        )
    }
}
