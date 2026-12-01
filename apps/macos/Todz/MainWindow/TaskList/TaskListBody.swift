import SwiftUI
import TodzKit

struct TaskListBody: View {
    let state: TaskListState
    let item: SidebarItem
    let arriving: Set<RowIdentity>
    let focus: FocusState<MainWindowFocus?>.Binding
    @Environment(AppModel.self) private var model
    @Environment(MainWindowState.self) private var windowState

    var body: some View {
        switch state {
        case .loading:
            SkeletonRows()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        case let .failed(loadFailure):
            FailureView(banner: loadFailure)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .empty:
            emptyState
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case let .rows(sections):
            TaskRows(sections: sections, item: item, arriving: arriving, focus: focus)
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label {
                Text(item.emptyTitle)
            } icon: {
                Image(systemName: item.symbol)
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(Color.accentColor)
            }
        } description: {
            Text(item.emptyBody)
        } actions: {
            if item != .done {
                Button(MainWindowCopy.newTask) { windowState.requestNewTask(model: model) }
            }
        }
    }
}
