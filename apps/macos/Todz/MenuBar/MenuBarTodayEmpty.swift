import SwiftUI
import TodzKit

private let emptySymbol = "sun.max"

struct MenuBarTodayEmpty: View {
    var body: some View {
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
}
