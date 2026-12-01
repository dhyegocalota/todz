import SwiftUI
import TodzKit

private let targetedOpacity: Double = 0.2

struct TaskDropTarget: ViewModifier {
    let projectIdentifier: String?
    @Environment(AppModel.self) private var model
    @State private var isTargeted = false

    func body(content: Content) -> some View {
        content
            .dropDestination(for: String.self, action: accept, isTargeted: { isTargeted = $0 })
            .background(isTargeted ? Color.accentColor.opacity(targetedOpacity) : Color.clear, in: RoundedRectangle(cornerRadius: FormMetrics.fieldCornerRadius, style: .continuous))
    }

    private func accept(_ texts: [String], _ location: CGPoint) -> Bool {
        guard let projectIdentifier else { return false }
        let keys = texts.compactMap(TaskTransfer.key(of:))
        guard !keys.isEmpty else { return false }
        Task {
            for key in keys {
                await model.move(task: key, toProject: projectIdentifier)
            }
        }
        return true
    }
}

extension View {
    func taskDropTarget(projectIdentifier: String?) -> some View {
        modifier(TaskDropTarget(projectIdentifier: projectIdentifier))
    }
}
