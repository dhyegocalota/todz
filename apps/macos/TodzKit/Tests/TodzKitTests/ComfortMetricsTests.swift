import Testing
@testable import TodzKit

private let windowHitTargetFloor = 28.0
private let popoverHitTargetFloor = 24.0

@Suite struct ComfortMetricsTests {
    @Test func theWindowAndTheWidgetsHaveHitTargetsOfAtLeastTwentyEightPoints() {
        #expect(ComfortMetrics.HitTarget.window >= windowHitTargetFloor)
        #expect(ComfortMetrics.HitTarget.widget >= windowHitTargetFloor)
        #expect(ComfortMetrics.HitTarget.popoverHeaderButton >= windowHitTargetFloor)
    }

    @Test func thePopoverHasHitTargetsOfAtLeastTwentyFourPoints() {
        #expect(ComfortMetrics.HitTarget.popover >= popoverHitTargetFloor)
    }

    @Test func everyRowIsTallEnoughToHoldItsSurfacesHitTarget() {
        #expect(ComfortMetrics.RowHeight.windowRow >= ComfortMetrics.HitTarget.window)
        #expect(ComfortMetrics.RowHeight.popoverRow >= ComfortMetrics.HitTarget.popover)
        #expect(ComfortMetrics.RowHeight.popoverCard >= ComfortMetrics.HitTarget.window)
        #expect(ComfortMetrics.RowHeight.composer >= ComfortMetrics.HitTarget.window)
        #expect(ComfortMetrics.RowHeight.strip >= ComfortMetrics.HitTarget.popover)
        #expect(ComfortMetrics.RowHeight.widgetMediumRow >= ComfortMetrics.HitTarget.widget)
        #expect(ComfortMetrics.RowHeight.widgetLargeRow >= ComfortMetrics.RowHeight.widgetMediumRow)
    }

    @Test func aTwoLineWindowRowIsTallerThanAOneLineRow() {
        #expect(ComfortMetrics.RowHeight.windowTwoLineRow > ComfortMetrics.RowHeight.windowRow)
    }

    @Test func theRadiiGrowFromRowToCardToPanel() {
        #expect(ComfortMetrics.Radius.row < ComfortMetrics.Radius.card)
        #expect(ComfortMetrics.Radius.card < ComfortMetrics.Radius.panel)
    }

    @Test func theSpacingScaleGrowsStrictly() {
        let scale = [
            ComfortMetrics.Spacing.extraSmall,
            ComfortMetrics.Spacing.small,
            ComfortMetrics.Spacing.medium,
            ComfortMetrics.Spacing.large,
            ComfortMetrics.Spacing.extraLarge,
        ]
        #expect(scale == scale.sorted())
        #expect(Set(scale).count == scale.count)
    }

    @Test func theWidgetRowsStillFitTheirFamilies() {
        let headerAndGaps = 28.0
        #expect(headerAndGaps + 3 * ComfortMetrics.RowHeight.widgetMediumRow <= ComfortMetrics.WidgetFamilyHeight.medium)
        #expect(headerAndGaps + 7 * ComfortMetrics.RowHeight.widgetLargeRow <= ComfortMetrics.WidgetFamilyHeight.large)
    }

    @Test func thePopoverIsFourHundredPointsWideAndUpToSixHundredTall() {
        #expect(ComfortMetrics.Popover.width == 400)
        #expect(ComfortMetrics.Popover.maximumHeight == 600)
    }
}
