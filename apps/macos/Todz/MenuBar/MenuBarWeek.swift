import SwiftUI
import TodzKit

private let weekSymbol = "calendar"

struct MenuBarWeek: View {
    let weekAhead: WeekAhead
    let focus: FocusState<MenuBarFocus?>.Binding
    let navigate: (MenuBarDirection) -> Void
    @AppStorage(WeekAheadPreference.storageKey) private var isExpanded = WeekAheadPreference.isExpandedByDefault

    var body: some View {
        VStack(alignment: .leading) {
            MenuBarDisclosureStrip(
                symbol: weekSymbol,
                title: MenuBarCopy.thisWeek(count: weekAhead.totalCount),
                target: .weekAhead,
                isExpanded: $isExpanded,
                focus: focus,
                navigate: navigate
            )
            if isExpanded {
                ForEach(weekAhead.shownDays, id: \.day) { weekDay in
                    MenuBarWeekDayHeader(day: weekDay.day)
                    ForEach(weekDay.tasks, id: \.key) { task in
                        MenuBarRow(task: task, isUpNext: false, item: .upcoming, focus: focus, navigate: navigate)
                    }
                }
                if weekAhead.hiddenCount > 0 {
                    MenuBarWeekShowAll()
                }
            }
        }
        .todzMotion(.disclosure, value: isExpanded)
        .todzMotion(.disclosure, value: weekAhead.shownKeys)
    }
}
