import Foundation
import Testing
@testable import TodzKit

private let diagramWord = "Diagram"
private let longParagraph = String(repeating: "Write the launch post ", count: 30)
private let blankNotes: [String?] = [nil, "", "   \n\n  "]

@Suite struct NoteExcerptTests {
    @Test func stripsMarkdownSyntaxAndJoinsBlocksWithSpaces() throws {
        let excerpt = try #require(NoteExcerpt.of(markdown: "# Plan\n\nShip **today**.\n\n- [ ] Draft\n- [x] Review"))
        #expect(excerpt.text(diagramWord: diagramWord) == "Plan Ship today. Draft Review")
    }

    @Test func showsAMermaidBlockAsTheDiagramWord() throws {
        let excerpt = try #require(NoteExcerpt.of(markdown: "Before\n\n```mermaid\nflowchart LR\n  A --> B\n```\n\nAfter"))
        #expect(excerpt.parts == [.text("Before"), .diagram, .text("After")])
        #expect(excerpt.text(diagramWord: "Diagramme") == "Before Diagramme After")
    }

    @Test func aNoteThatIsOnlyADiagramIsTheWord() throws {
        let excerpt = try #require(NoteExcerpt.of(markdown: "```mermaid\nflowchart LR\n  A --> B\n```"))
        #expect(excerpt.parts == [.diagram])
        #expect(excerpt.text(diagramWord: diagramWord) == diagramWord)
    }

    @Test func keepsTableCellsLinkTextImageTextAndCode() throws {
        let markdown = "| Step | Owner |\n|------|-------|\n| Draft | Ana |\n\nSee [the site](https://todz.app), ![the screen](https://todz.app/a.png) and `npm test`.\n\n```swift\nlet answer = 42\n```"
        let excerpt = try #require(NoteExcerpt.of(markdown: markdown))
        #expect(excerpt.text(diagramWord: diagramWord) == "Step Owner Draft Ana See the site, the screen and npm test. let answer = 42")
    }

    @Test func keepsFootnoteTextWithoutItsMarker() throws {
        let excerpt = try #require(NoteExcerpt.of(markdown: "Shipped in 0.3[^1].\n\n[^1]: See the release notes."))
        #expect(excerpt.text(diagramWord: diagramWord) == "Shipped in 0.3. See the release notes.")
    }

    @Test func dropsRawHTML() throws {
        let excerpt = try #require(NoteExcerpt.of(markdown: "Hi <b>there</b>\n\n<div>hidden</div>"))
        #expect(excerpt.text(diagramWord: diagramWord) == "Hi there")
    }

    @Test func keepsWordsApartAcrossInlineHTML() throws {
        let excerpt = try #require(NoteExcerpt.of(markdown: "Call<br>the bank"))
        #expect(excerpt.text(diagramWord: diagramWord) == "Call the bank")
    }

    @Test func isNilForInvisibleFormatCharactersAlone() {
        #expect(NoteExcerpt.of(markdown: "\u{200B}\u{2060}") == nil)
    }

    @Test func isNilWhenOnlyRawHTMLIsLeft() {
        #expect(NoteExcerpt.of(markdown: "<div>hidden</div>") == nil)
    }

    @Test(arguments: blankNotes)
    func isNilForBlankNotes(notes: String?) {
        #expect(NoteExcerpt.of(markdown: notes) == nil)
    }

    @Test func endsALongNoteWithAnEllipsisWithinTheBound() throws {
        let text = try #require(NoteExcerpt.of(markdown: longParagraph)).text(diagramWord: diagramWord)
        #expect(text.count <= NoteExcerpt.maxLength)
        #expect(text.count > NoteExcerpt.maxLength - 10)
        #expect(text.hasSuffix("…"))
    }

    @Test func survivesACodableRoundTrip() throws {
        let excerpt = try #require(NoteExcerpt.of(markdown: "Before\n\n```mermaid\nA --> B\n```"))
        let decoded = try JSONDecoder().decode(NoteExcerpt.self, from: JSONEncoder().encode(excerpt))
        #expect(decoded == excerpt)
    }
}
