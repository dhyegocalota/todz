import TodzKit

struct AddFlow {
    let titles: [String]
    let list: DestinationList?

    var highlighted: DestinationOption? {
        list?.highlighted
    }

    func moving(_ direction: MenuBarDirection) -> AddFlow {
        guard var list else { return self }
        list.moveHighlight(direction)
        return AddFlow(titles: titles, list: list)
    }

    func selecting(_ option: DestinationOption) -> AddFlow {
        guard let list else { return self }
        return AddFlow(titles: titles, list: DestinationList(options: list.options, preselected: option.projectIdentifier))
    }
}
