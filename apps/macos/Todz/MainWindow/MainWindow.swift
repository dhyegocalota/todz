import SwiftUI
import TodzKit

private let sidebarMinimumWidth: CGFloat = 200
private let sidebarIdealWidth: CGFloat = 248
private let sidebarMaximumWidth: CGFloat = 300
private let listMinimumWidth: CGFloat = 380
private let inspectorMinimumWidth: CGFloat = 260
private let inspectorIdealWidth: CGFloat = 340
private let inspectorMaximumWidth: CGFloat = 420
private let contentMinimumHeight: CGFloat = 480

struct MainWindow: View {
    let workspace: Workspace
    @Environment(AppModel.self) private var model
    @Environment(MainWindowState.self) private var windowState
    @FocusState private var focus: MainWindowFocus?
    @State private var titleFlightFrames = TitleFlightFrames()

    var body: some View {
        @Bindable var windowState = windowState
        ZStack {
            Color.clear
                .frame(minWidth: minimumContentWidth, minHeight: contentMinimumHeight)
            NavigationSplitView {
                SidebarView(workspace: workspace)
                    .navigationSplitViewColumnWidth(min: sidebarMinimumWidth, ideal: sidebarIdealWidth, max: sidebarMaximumWidth)
            } detail: {
                if isOnKeyScreen {
                    KeyScreen()
                }
                if !isOnKeyScreen {
                    TaskListView(workspace: workspace, item: model.selectedItem, focus: $focus)
                        .inspector(isPresented: $windowState.isInspectorPresented) {
                            InspectorView(item: model.selectedItem, focus: $focus)
                                .inspectorColumnWidth(min: inspectorMinimumWidth, ideal: inspectorIdealWidth, max: inspectorMaximumWidth)
                        }
                }
            }
        }
        .coordinateSpace(.named(titleFlightSpace))
        .environment(titleFlightFrames)
        .defaultFocus($focus, MainWindowFocus(windowState.openingFocus))
        .onDisappear { windowState.windowClosed() }
        .sheet(item: $windowState.sheet) { kind in
            NameSheet(kind: kind)
        }
        .sheet(isPresented: $windowState.isChoosingWorkspace) {
            WorkspaceChooserSheet()
        }
        .sheet(item: $windowState.deletion) { kind in
            DeleteConfirmSheet(kind: kind)
        }
        .sheet(item: $windowState.duePickerTask) { key in
            if let boardTask = model.boardTask(key) {
                DuePicker(task: boardTask, model: model) { windowState.duePickerTask = nil }
            }
        }
        .onChange(of: isDuePickerTaskGone) { _, isGone in
            guard isGone else { return }
            windowState.duePickerTask = nil
        }
        .onChange(of: windowState.focusRequest) { _, request in
            guard let request else { return }
            windowState.focusRequest = nil
            Task { focus = request }
        }
    }

    private var isDuePickerTaskGone: Bool {
        guard let duePickerTask = windowState.duePickerTask else { return false }
        return model.boardTask(duePickerTask) == nil
    }

    private var isOnKeyScreen: Bool {
        model.selectedItem == .connectAgent
    }

    private var minimumContentWidth: CGFloat {
        let isInspectorShown = windowState.isInspectorPresented && !isOnKeyScreen
        guard isInspectorShown else { return listMinimumWidth }
        return listMinimumWidth + inspectorIdealWidth
    }
}
