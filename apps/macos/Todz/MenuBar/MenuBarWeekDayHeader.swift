import SwiftUI
import TodzKit

private let tomorrowOffset = 1

struct MenuBarWeekDayHeader: View {
    let day: CalendarDate
    @Environment(AppModel.self) private var model

    var body: some View {
        Text(title)
            .font(.callout.weight(.semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, ComfortMetrics.Spacing.medium)
            .padding(.horizontal)
            .padding(.top, ComfortMetrics.Spacing.small)
            .accessibilityAddTraits(.isHeader)
    }

    private var title: String {
        guard day != model.today.adding(days: tomorrowOffset) else { return MainWindowCopy.tomorrow }
        return DayFormat.weekdayAndDay(day: day, timeZone: model.timeZone)
    }
}
