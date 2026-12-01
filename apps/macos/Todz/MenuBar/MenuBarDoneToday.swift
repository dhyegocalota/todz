import SwiftUI
import TodzKit

private let doneSymbol = "checkmark"

struct MenuBarDoneToday: View {
    let tasks: [BoardTask]
    let focus: FocusState<MenuBarFocus?>.Binding
    @Binding var isExpanded: Bool
    let navigate: (MenuBarDirection) -> Void

    var body: some View {
        VStack(alignment: .leading) {
            MenuBarDisclosureStrip(
                symbol: doneSymbol,
                title: MenuBarCopy.doneToday(count: tasks.count),
                target: .doneToday,
                isExpanded: $isExpanded,
                focus: focus,
                navigate: navigate
            )
            if isExpanded {
                ForEach(tasks, id: \.key) { task in
                    MenuBarRow(task: task, isUpNext: false, focus: focus, navigate: navigate)
                }
            }
        }
        .todzMotion(.disclosure, value: isExpanded)
    }
}
