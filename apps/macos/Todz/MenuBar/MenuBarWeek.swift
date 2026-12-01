import SwiftUI
import TodzKit

private let weekSymbol = "calendar"

struct MenuBarWeek: View {
    static let stripAnchor = "menu-bar-week-strip"

    let weekAhead: WeekAhead
    let focus: FocusState<MenuBarFocus?>.Binding
    let navigate: (MenuBarDirection) -> Void
    let scroll: ScrollViewProxy
    @AppStorage(WeekAheadPreference.storageKey) private var isExpanded = WeekAheadPreference.isExpandedByDefault
    @Environment(\.accessibilityReduceMotion) private var isReduceMotionOn

    var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            MenuBarDisclosureStrip(
                symbol: weekSymbol,
                title: MenuBarCopy.thisWeek(count: weekAhead.totalCount),
                target: .weekAhead,
                isExpanded: $isExpanded,
                focus: focus,
                navigate: navigate
            )
            .id(Self.stripAnchor)
            if isExpanded {
                ForEach(weekAhead.shownDays, id: \.day) { weekDay in
                    MenuBarWeekDayHeader(day: weekDay.day)
                    ForEach(weekDay.tasks, id: \.key) { task in
                        MenuBarRow(task: task, isUpNext: false, item: .upcoming, focus: focus, navigate: navigate)
                    }
                }
                if weekAhead.hiddenCount > 0 {
                    MenuBarWeekShowAll(focus: focus, navigate: navigate)
                }
            }
        }
        .todzMotion(.disclosure, value: isExpanded)
        .todzMotion(.disclosure, value: weekAhead.shownKeys)
        .onChange(of: isExpanded) { _, isExpanded in
            guard isExpanded else { return }
            Task { scrollToStrip() }
        }
    }

    private func scrollToStrip() {
        let animation = isReduceMotionOn ? nil : MotionSpec.of(.disclosure, isReduceMotionOn: false, index: 0).animation
        withAnimation(animation) { scroll.scrollTo(Self.stripAnchor, anchor: .top) }
    }
}
