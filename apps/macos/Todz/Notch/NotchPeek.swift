import SwiftUI
import TodzKit

private let openWindowSymbol = "arrow.up.forward.app"
private let reminderSymbol = "bell.fill"

struct NotchPeek: View {
    let appModel: AppModel
    let windowState: MainWindowState
    let announcement: ReminderAnnouncement?
    let notchWidth: CGFloat
    let notchHeight: CGFloat
    let earRadius: CGFloat

    var body: some View {
        if let workspace = appModel.activeWorkspace {
            let day = day(of: workspace)
            VStack(spacing: .zero) {
                HStack(spacing: .zero) {
                    ear(alignment: .leading) { leadingEar(day: day) }
                    Spacer().frame(width: notchWidth)
                    ear(alignment: .trailing) { trailingEar }
                }
                .frame(height: notchHeight)
                line(day: day)
                    .frame(maxHeight: .infinity)
            }
            .foregroundStyle(.white)
        }
    }

    private func ear(alignment: Alignment, @ViewBuilder content: () -> some View) -> some View {
        content()
            .padding(alignment == .leading ? .leading : .trailing, earRadius + NotchLayout.peekEarInset)
            .frame(maxWidth: .infinity, alignment: alignment)
    }

    private func leadingEar(day: MenuBarDay) -> some View {
        HStack(spacing: NotchLayout.peekEarSpacing) {
            MenuBarDayRing(progress: day.progress)
                .frame(width: MenuBarMetrics.dayRingDiameter, height: MenuBarMetrics.dayRingDiameter)
            Text(day.leftCount, format: .number)
                .font(.title2.weight(.semibold))
                .monospacedDigit()
        }
    }

    private var trailingEar: some View {
        Image(systemName: openWindowSymbol)
            .font(.title3)
            .foregroundStyle(.secondary)
            .frame(width: NotchLayout.peekTargetSize, height: NotchLayout.peekTargetSize)
    }

    @ViewBuilder private func line(day: MenuBarDay) -> some View {
        if let announcement {
            Label(ReminderCopy.notchLine(time: announcement.dueTime, title: announcement.title), systemImage: reminderSymbol)
                .font(.title3)
                .lineLimit(1)
                .truncationMode(.tail)
                .padding(.horizontal, NotchLayout.peekHorizontalPadding)
                .transition(.opacity)
        } else if let upNext = day.upNext {
            Text(MenuBarCopy.peekNext(title: upNext.task.title))
                .font(.title3)
                .lineLimit(1)
                .truncationMode(.tail)
                .padding(.horizontal, NotchLayout.peekHorizontalPadding)
        } else if day.screen == .allDone {
            Text(MenuBarCopy.allDoneTitle)
                .font(.title3)
        }
    }

    private func day(of workspace: Workspace) -> MenuBarDay {
        let state = TaskListState.of(workspace: workspace, item: .today, model: appModel, lingers: windowState.lingers)
        return MenuBarDay(
            open: state.todaySections.prefix(1).flatMap(\.tasks),
            doneToday: state.todaySections.dropFirst().flatMap(\.tasks),
            pendingCount: state.todaySections.flatMap(\.pendingTasks).count,
            isClosingDay: false,
            load: state.menuBarLoad
        )
    }
}
