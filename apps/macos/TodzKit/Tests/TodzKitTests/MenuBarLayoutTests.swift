import Testing
@testable import TodzKit

private let glyphWidth = 18.0
private let glyphInkRight = glyphWidth - MenuBarLayout.glyphTrailingInset

@Suite struct MenuBarLayoutTests {
    @Test func theGlyphArtworkEndsTwoAndAHalfPointsBeforeItsBox() {
        #expect(MenuBarLayout.glyphTrailingInset == 2.5)
    }

    @Test func theCountStartsOneAndAHalfPointsAfterTheGlyphInk() {
        #expect(MenuBarLayout.countGap == 1.5)
        #expect(MenuBarLayout.textOrigin(glyphWidth: glyphWidth) - glyphInkRight == MenuBarLayout.countGap)
    }

    @Test func theCountTucksIntoTheGlyphMargin() {
        #expect(MenuBarLayout.glyphSpacing == -1)
        #expect(MenuBarLayout.textOrigin(glyphWidth: glyphWidth) == 17)
    }

    @Test func theCountRisesHalfAPointToSitOnTheCheckmarkBaseline() {
        #expect(MenuBarLayout.countRise == 0.5)
    }

    @Test func theRibbonPillIsEighteenPointsTallWithSixPointsOfInset() {
        #expect(MenuBarLayout.ribbonPillHeight == 18)
        #expect(MenuBarLayout.ribbonPillInset == 6)
    }

    @Test func theCountPulsePillIsAsTallAsTheRibbonPillWithHalfItsInset() {
        #expect(MenuBarLayout.countPillInset * 2 == MenuBarLayout.ribbonPillInset)
    }

    @Test func thePillWidthGrowsWithTheRevealAndKeepsTheInsetOnBothSides() {
        let textOrigin = MenuBarLayout.textOrigin(glyphWidth: glyphWidth)
        let closed = MenuBarLayout.ribbonPillWidth(textOrigin: textOrigin, revealedWidth: 0)
        let open = MenuBarLayout.ribbonPillWidth(textOrigin: textOrigin, revealedWidth: 100)
        #expect(closed == textOrigin + 2 * MenuBarLayout.ribbonPillInset)
        #expect(open - closed == 100)
    }

    @Test func increaseContrastDarkensTheAccentByTwentyPercent() {
        #expect(MenuBarLayout.increasedContrastDarkening == 0.2)
    }
}
