import SwiftUI
import TodzKit

struct MenuBarTodayRows: View {
    let day: MenuBarDay
    let pendingTasks: [PendingTask]
    let focus: FocusState<MenuBarFocus?>.Binding
    @Binding var isDoneTodayExpanded: Bool
    let navigate: (MenuBarDirection) -> Void
    let maximumHeight: CGFloat
    @Environment(AppModel.self) private var model
    @State private var contentHeight: CGFloat = .zero

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                rows(scroll: scroll)
            }
            .frame(height: min(contentHeight, maximumHeight))
        }
    }

    private func rows(scroll: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: .zero) {
            if day.screen == .empty {
                MenuBarTodayEmpty()
            }
            if day.screen == .allDone {
                MenuBarAllDone()
            }
            if let upNext = day.upNext {
                MenuBarUpNext(task: upNext, focus: focus, navigate: navigate)
            }
            ForEach(day.queue, id: \.key) { task in
                MenuBarRow(task: task, isUpNext: false, focus: focus, navigate: navigate)
            }
            ForEach(pendingTasks, id: \.idempotencyKey) { pendingTask in
                PendingTaskRow(task: pendingTask, item: .today)
                    .padding(.horizontal)
            }
            if showsDoneToday {
                MenuBarDoneToday(tasks: day.doneToday, focus: focus, isExpanded: $isDoneTodayExpanded, navigate: navigate)
            }
            if let weekAhead = model.weekAhead, day.showsWeekAhead(weekAhead) {
                MenuBarWeek(weekAhead: weekAhead, focus: focus, navigate: navigate, scroll: scroll)
            }
        }
        .padding(.top)
        .padding(.bottom, ComfortMetrics.Spacing.medium)
        .onGeometryChange(for: CGFloat.self, of: \.size.height) { contentHeight = $0 }
    }

    private var showsDoneToday: Bool {
        day.screen != .closingDay && !day.doneToday.isEmpty
    }
}
