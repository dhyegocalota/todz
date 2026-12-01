import SwiftUI
import TodzKit
import WidgetKit

private let allDoneSymbol = "checkmark.circle.fill"

struct NextUpView: View {
    let entry: TodayEntry

    var body: some View {
        content
            .widgetURL(link.url(scheme: AppLinkScheme.required(bundle: .main)))
    }

    @ViewBuilder private var content: some View {
        switch (entry.content(of: .small), entry.widgetDay) {
        case let (.today(today), .some(widgetDay)):
            labeled { todayBody(today, widgetDay: widgetDay) }
        case (.empty, _):
            labeled {
                Text(WidgetCopy.clearDay)
                    .font(.title3)
                    .fontWeight(.semibold)
            }
        default:
            WidgetPrompt(title: WidgetCopy.nextUp)
        }
    }

    private var link: WidgetLink {
        guard case let .today(today) = entry.content(of: .small), let key = today.nextUp?.key else { return .today }
        return .task(key)
    }

    private func labeled(@ViewBuilder _ body: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: ComfortMetrics.Spacing.extraSmall) {
            HStack {
                WidgetBrandGlyph()
                Text(WidgetCopy.nextUp)
                    .font(.headline)
                    .unredacted()
                    .accessibilityAddTraits(.isHeader)
            }
            body()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder private func todayBody(_ today: WidgetToday, widgetDay: WidgetDay) -> some View {
        switch today.nextUp {
        case let .some(task):
            NextUpTask(task: task, widgetDay: widgetDay, openCount: today.openCount, isWashShown: entry.showsDayTemperature)
        case .none:
            Image(systemName: allDoneSymbol)
                .font(.title)
                .foregroundStyle(Color.accentColor)
                .widgetAccentable()
            Text(WidgetCopy.allDone)
                .font(.title3)
                .fontWeight(.semibold)
            Text(MenuBarCopy.doneToday(count: today.doneCount))
                .font(.callout)
                .foregroundStyle(.secondary)
                .todzCountTransition()
                .invalidatableContent()
        }
    }
}
