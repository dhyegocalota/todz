import SwiftUI
import TodzKit

private let emptySymbol = "sun.max"

struct MenuBarTodayBody: View {
    let state: TaskListState
    let day: MenuBarDay
    let focus: FocusState<MenuBarFocus?>.Binding
    @Binding var isDoneTodayExpanded: Bool
    let navigate: (MenuBarDirection) -> Void
    let maximumHeight: CGFloat

    var body: some View {
        Group {
            switch day.screen {
            case .loading:
                SkeletonRows(hitTarget: ComfortMetrics.HitTarget.popover, rowHeight: ComfortMetrics.RowHeight.popoverRow)
            case .failed:
                failure
            case .dayClosed:
                centeredLines(title: MenuBarCopy.dayClosedTitle, detail: MenuBarCopy.dayClosedBody)
            case .empty:
                empty
            case .closingDay, .allDone, .active:
                MenuBarTodayRows(day: day, pendingTasks: pendingTasks, focus: focus, isDoneTodayExpanded: $isDoneTodayExpanded, navigate: navigate, maximumHeight: maximumHeight)
            }
        }
        .todzMotion(.skeletonToRows, value: day.screen)
    }

    @ViewBuilder private var failure: some View {
        if case let .failed(loadFailure) = state {
            FailureView(banner: loadFailure)
                .padding(.vertical)
        }
    }

    private var empty: some View {
        ContentUnavailableView {
            Label {
                Text(MainWindowCopy.todayEmptyTitle)
            } icon: {
                Image(systemName: emptySymbol)
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(Color.accentColor)
            }
        } description: {
            Text(MainWindowCopy.todayEmptyBody)
        }
        .padding(.vertical)
    }

    private var pendingTasks: [PendingTask] {
        guard case let .rows(sections) = state else { return [] }
        return sections.flatMap(\.pendingTasks)
    }

    private func centeredLines(title: String, detail: String) -> some View {
        VStack {
            Text(title)
                .font(.title3)
            Text(detail)
                .font(.callout)
        }
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity)
        .padding()
    }
}
