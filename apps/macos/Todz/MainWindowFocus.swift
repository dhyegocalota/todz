import TodzKit

enum MainWindowFocus: Hashable {
    case addField
    case list
    case inspectorTitle
    case expandedTitle

    init(_ openingFocus: OpeningFocus) {
        switch openingFocus {
        case .addField: self = .addField
        case .list: self = .list
        }
    }
}
