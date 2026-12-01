// NB ADR 0129: hit targets are at least 28 points in the app and 24 in the popover.
public enum ComfortMetrics {
    public enum Spacing {
        public static let extraSmall = 4.0
        public static let small = 8.0
        public static let medium = 12.0
        public static let large = 16.0
        public static let extraLarge = 24.0
    }

    public enum HitTarget {
        public static let window = 28.0
        public static let popover = 24.0
        public static let popoverHeaderButton = 28.0
        public static let widget = 28.0
    }

    public enum RowHeight {
        public static let windowRow = 44.0
        public static let windowTwoLineRow = 60.0
        public static let popoverRow = 40.0
        public static let popoverCard = 72.0
        public static let composer = 40.0
        public static let strip = 32.0
        public static let widgetMediumRow = 32.0
        public static let widgetLargeRow = 40.0
    }

    public enum Radius {
        public static let row = 8.0
        public static let card = 12.0
        public static let panel = 18.0
    }

    public enum Popover {
        public static let width = 400.0
        public static let maximumHeight = 600.0
    }

    public enum WidgetFamilyHeight {
        public static let medium = 138.0
        public static let large = 350.0
    }

    public enum CardShadow {
        public static let opacity = 0.08
        public static let radius = 12.0
        public static let offset = 4.0
    }
}
