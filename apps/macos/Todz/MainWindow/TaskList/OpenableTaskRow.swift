import SwiftUI
import TodzKit

struct OpenableTaskRow: View {
    let task: BoardTask
    let item: SidebarItem
    let focus: FocusState<MainWindowFocus?>.Binding
    @Environment(MainWindowState.self) private var windowState

    var body: some View {
        Group {
            if isOpen {
                ExpandedTaskRow(task: task, item: item, focus: focus)
            }
            if !isOpen {
                TaskRow(task: task, item: item)
            }
        }
        .todzMotion(.expand, value: isOpen)
    }

    private var isOpen: Bool {
        windowState.expansion.isOpen(task.key)
    }
}
