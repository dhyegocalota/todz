import SwiftUI

extension SidebarRowSize {
    public static func comfortable(from size: SidebarRowSize) -> SidebarRowSize {
        switch size {
        case .small: .medium
        case .medium, .large: .large
        @unknown default: .large
        }
    }
}
