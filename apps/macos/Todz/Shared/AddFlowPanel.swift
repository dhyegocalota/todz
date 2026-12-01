import SwiftUI
import TodzKit

private let returnSymbol = "return"
private let rowSpacing: CGFloat = 2
private let rowVerticalPadding: CGFloat = 4
private let rowHorizontalPadding: CGFloat = 8
private let highlightOpacity: Double = 0.18
private let maximumDestinationHeight: CGFloat = 180
private let minimumRowHeight: CGFloat = 28
private let workspaceSeparator = "›"

struct AddFlowPanel: View {
    let flow: AddFlow
    let onChoose: (DestinationOption) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: rowSpacing) {
            content
            Text(hint)
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, rowHorizontalPadding)
                .padding(.top, rowVerticalPadding)
        }
        .padding(.horizontal, FormMetrics.fieldHorizontalPadding)
        .padding(.vertical, FormMetrics.fieldVerticalPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .modifier(GlassSurface(cornerRadius: FormMetrics.panelCornerRadius))
    }

    @ViewBuilder private var content: some View {
        switch flow {
        case let .preview(titles): AddPreviewRows(preview: AddPreview(titles: titles))
        case let .destination(_, list): AddDestinationRows(list: list, onChoose: onChoose)
        }
    }

    private var hint: String {
        switch flow {
        case .preview: AddFlowCopy.previewHint
        case .destination: AddFlowCopy.destinationHint
        }
    }
}

private struct AddPreviewRows: View {
    let preview: AddPreview

    var body: some View {
        VStack(alignment: .leading, spacing: rowSpacing) {
            Text(AddFlowCopy.addTasks(count: preview.titles.count))
                .font(.headline)
                .padding(.horizontal, rowHorizontalPadding)
            ForEach(Array(preview.shown.enumerated()), id: \.offset) { _, title in
                Text(title)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .padding(.horizontal, rowHorizontalPadding)
                    .padding(.vertical, rowVerticalPadding)
            }
            if preview.hiddenCount > 0 {
                Text(AddFlowCopy.moreTasks(count: preview.hiddenCount))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, rowHorizontalPadding)
            }
        }
    }
}

private struct AddDestinationRows: View {
    let list: DestinationList
    let onChoose: (DestinationOption) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: rowSpacing) {
            Text(AddFlowCopy.destinationHeader)
                .font(.headline)
                .padding(.horizontal, rowHorizontalPadding)
            rows
        }
    }

    @ViewBuilder private var rows: some View {
        if shownOptions.isEmpty {
            Text(AddFlowCopy.noDestination)
                .foregroundStyle(.secondary)
                .padding(.horizontal, rowHorizontalPadding)
                .padding(.vertical, rowVerticalPadding)
        }
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: rowSpacing) {
                    ForEach(shownOptions) { option in
                        AddDestinationRow(option: option, isHighlighted: option == list.highlighted) { onChoose(option) }
                            .id(option.id)
                    }
                }
            }
            .frame(maxHeight: maximumDestinationHeight)
            .onChange(of: list.highlightedIdentifier) { _, identifier in
                guard let identifier else { return }
                proxy.scrollTo(identifier)
            }
        }
    }

    private var shownOptions: [DestinationOption] {
        list.shown
    }
}

private struct AddDestinationRow: View {
    let option: DestinationOption
    let isHighlighted: Bool
    let onChoose: () -> Void

    var body: some View {
        HStack {
            Text(option.workspaceName)
                .foregroundStyle(.secondary)
            Text(workspaceSeparator)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text(option.projectName)
            Spacer()
            if isHighlighted {
                Image(systemName: returnSymbol)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
        }
        .lineLimit(1)
        .padding(.horizontal, rowHorizontalPadding)
        .padding(.vertical, rowVerticalPadding)
        .frame(minHeight: minimumRowHeight)
        .background(isHighlighted ? Color.accentColor.opacity(highlightOpacity) : Color.clear, in: RoundedRectangle(cornerRadius: FormMetrics.fieldCornerRadius, style: .continuous))
        .contentShape(Rectangle())
        .onTapGesture(perform: onChoose)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(option.label)
        .accessibilityAddTraits(isHighlighted ? .isSelected : [])
        .accessibilityAction(.default, onChoose)
    }
}
