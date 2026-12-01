import SwiftUI
import TodzKit

struct NotchContent: View {
    let model: AppModel
    let windowState: MainWindowState
    let panel: MenuBarPanel
    let dayClose: DayCloseCoordinator
    let morningGlance: MorningGlanceCoordinator
    let ribbon: RibbonCoordinator
    let updater: AppUpdater?
    let languageModel: LanguageModel

    var body: some View {
        MenuBarPopover()
            .environment(model)
            .environment(windowState)
            .environment(panel)
            .environment(dayClose)
            .environment(morningGlance)
            .environment(ribbon)
            .environment(updater)
            .environment(languageModel)
            .environment(\.locale, languageModel.locale)
            .languageDirection()
            .id(languageModel.language)
    }
}
