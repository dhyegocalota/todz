import SwiftUI
import TodzKit

private let pendingSymbol = "circle.dashed"
private let stripSpacing: CGFloat = 8
private let previewLineSpacing: CGFloat = 4
private let stripPadding: CGFloat = 12

struct AddTaskConfirmStrip: View {
    let flow: AddFlow
    let onSelect: (DestinationOption) -> Void
    let onConfirm: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: stripSpacing) {
            if flow.titles.count > 1 {
                preview
            }
            HStack(spacing: stripSpacing) {
                if let list = flow.list, let highlighted = list.highlighted {
                    Text(AddFlowCopy.destinationHeader)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    DestinationChip(list: list, highlighted: highlighted, onSelect: onSelect)
                }
                Spacer()
                Button(confirmTitle, action: onConfirm)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(stripPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(GlassSurface(cornerRadius: FormMetrics.panelCornerRadius))
    }

    private var preview: some View {
        let preview = AddPreview(titles: flow.titles)
        return VStack(alignment: .leading, spacing: previewLineSpacing) {
            ForEach(Array(preview.shown.enumerated()), id: \.offset) { _, title in
                HStack {
                    Image(systemName: pendingSymbol)
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                    Text(title)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                .font(.callout)
            }
            if preview.hiddenCount > 0 {
                Text(AddFlowCopy.moreTasks(count: preview.hiddenCount))
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var confirmTitle: String {
        flow.titles.count > 1 ? AddFlowCopy.addTasks(count: flow.titles.count) : AddFlowCopy.addTask
    }
}

private struct DestinationChip: View {
    let list: DestinationList
    let highlighted: DestinationOption
    let onSelect: (DestinationOption) -> Void

    var body: some View {
        Menu {
            Picker(AddFlowCopy.destinationHeader, selection: selection) {
                ForEach(workspaceNames, id: \.self) { workspaceName in
                    Section(workspaceName) {
                        ForEach(list.options.filter { $0.workspaceName == workspaceName }) { option in
                            Text(option.projectName).tag(option.projectIdentifier)
                        }
                    }
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } label: {
            Text(highlighted.label).chip()
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
    }

    private var workspaceNames: [String] {
        list.options.reduce(into: []) { names, option in
            guard !names.contains(option.workspaceName) else { return }
            names.append(option.workspaceName)
        }
    }

    private var selection: Binding<String> {
        Binding {
            highlighted.projectIdentifier
        } set: { identifier in
            guard let option = list.options.first(where: { $0.projectIdentifier == identifier }) else { return }
            onSelect(option)
        }
    }
}
