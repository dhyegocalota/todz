import SwiftUI
import TodzKit

private let openWindowSymbol = "arrow.up.forward.app"
private let reminderSymbol = "bell.fill"
private let overdueSymbol = "clock.badge.exclamationmark.fill"

struct NotchPeek: View {
    let appModel: AppModel
    let windowState: MainWindowState
    let announcement: NotchAnnouncement?
    let overdueCount: Int
    let notchWidth: CGFloat
    let notchHeight: CGFloat
    let earRadius: CGFloat
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        if let workspace = appModel.activeWorkspace {
            let day = MenuBarDay.today(of: workspace, appModel: appModel, windowState: windowState)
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
            MenuBarDayRing(progress: day.progress, track: NotchLayout.ringTrack(isContrastIncreased: contrast == .increased))
                .frame(width: MenuBarMetrics.dayRingDiameter, height: MenuBarMetrics.dayRingDiameter)
            Text(day.leftCount, format: .number)
                .font(.title2.weight(.semibold))
                .monospacedDigit()
                .overdueDotBesideTopTrailing(isShown: overdueCount > 0, isContrastIncreased: contrast == .increased)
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
            announcementLine(announcement)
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

    @ViewBuilder private func announcementLine(_ announcement: NotchAnnouncement) -> some View {
        switch announcement {
        case let .reminder(reminder):
            Label(ReminderCopy.notchLine(time: reminder.dueTime, title: reminder.title), systemImage: reminderSymbol)
        case let .overdue(moment):
            Label {
                Text(MenuBarCopy.overdue(moment))
            } icon: {
                Image(systemName: overdueSymbol)
                    .foregroundStyle(Color(nsColor: OverdueDot.color(isDark: true, isContrastIncreased: contrast == .increased)))
            }
        }
    }
}
