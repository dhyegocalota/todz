import Testing
@testable import TodzKit

@Suite struct AddLinesTests {
    @Test func severalLinesBecomeOneTitleEachWithTheirMarkersTrimmed() {
        #expect(AddLines.titles(of: "- one\n2. two\n\n[ ] three") == ["one", "two", "three"])
    }

    @Test func aSingleLineKeepsItsCharacters() {
        #expect(AddLines.titles(of: "1. Intro") == ["1. Intro"])
        #expect(AddLines.titles(of: "- buy milk") == ["- buy milk"])
    }

    @Test func everyMarkerKindIsTrimmed() {
        let text = "  * a \r\n+ b\n1) c\n• d\n- [x] e\n[X] f\n12. g\n- [ ] h"
        #expect(AddLines.titles(of: text) == ["a", "b", "c", "d", "e", "f", "g", "h"])
    }

    @Test func aMarkerWithoutTextCreatesNothing() {
        #expect(AddLines.titles(of: "- a\n-\n- [ ]\n* ") == ["a"])
    }

    @Test func aMarkerGluedToItsTextIsPartOfTheTitle() {
        #expect(AddLines.titles(of: "-5 degrees\n1.5 litres\n*bold*") == ["-5 degrees", "1.5 litres", "*bold*"])
    }

    @Test(arguments: ["", "   ", "\n\n", " \n\t\n "])
    func blankTextHasNoTitles(text: String) {
        #expect(AddLines.titles(of: text).isEmpty)
    }

    @Test func aSingleNonEmptyLineAmongBlanksIsATitle() {
        #expect(AddLines.titles(of: "\n  call Ana  \n\n") == ["call Ana"])
    }

    @Test func onlyOneMarkerIsTrimmedPerLine() {
        #expect(AddLines.titles(of: "- - a\n- 1. b") == ["- a", "1. b"])
    }
}
