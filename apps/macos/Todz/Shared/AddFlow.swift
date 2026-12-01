import TodzKit

enum AddFlow {
    case preview(titles: [String])
    case destination(titles: [String], list: DestinationList)

    var titles: [String] {
        switch self {
        case let .preview(titles), let .destination(titles, _): titles
        }
    }

    var isChoosingDestination: Bool {
        guard case .destination = self else { return false }
        return true
    }

    var highlighted: DestinationOption? {
        guard case let .destination(_, list) = self else { return nil }
        return list.highlighted
    }

    func moving(_ direction: MenuBarDirection) -> AddFlow {
        guard case .destination(let titles, var list) = self else { return self }
        list.moveHighlight(direction)
        return .destination(titles: titles, list: list)
    }

    func filtering(by query: String) -> AddFlow {
        guard case .destination(let titles, var list) = self else { return self }
        list.filter(by: query)
        return .destination(titles: titles, list: list)
    }
}
