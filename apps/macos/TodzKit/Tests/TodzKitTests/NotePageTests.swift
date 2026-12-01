import Foundation
import Testing
@testable import TodzKit

private let systemBlue = NoteAccent(red: 0, green: 0.478, blue: 1)
private let policy = "default-src 'none'; script-src todz-note:; style-src todz-note: 'unsafe-inline'; img-src https: data:; base-uri 'none'; form-action 'none'"
private let codeAndDiagram = "```swift\nlet answer = 42\n```\n\n```mermaid\nflowchart LR\n  A --> B\n```"

@Suite struct NotePageTests {
    @Test func opensWithTheContentSecurityPolicyBeforeAnythingItLoads() throws {
        let page = NotePage.html(markdown: "Plain words.", accent: systemBlue)
        let policyMeta = "<meta http-equiv=\"Content-Security-Policy\" content=\"\(policy)\">"
        let policyIndex = try #require(page.range(of: policyMeta)).lowerBound
        let firstLoadIndex = try #require(page.range(of: "todz-note:///")).lowerBound
        #expect(page.hasPrefix("<!doctype html>"))
        #expect(policyIndex < firstLoadIndex)
        #expect(page.contains("<meta name=\"referrer\" content=\"no-referrer\">"))
    }

    @Test func loadsOnlyItsStylesheetAndScriptWhenTheNoteHasNoCode() {
        let page = NotePage.html(markdown: "Plain words.", accent: systemBlue)
        #expect(page.contains("<link rel=\"stylesheet\" href=\"todz-note:///note.css\">"))
        #expect(page.contains("<script src=\"todz-note:///note.js\"></script>"))
        #expect(!page.contains(NoteAsset.highlighter.rawValue))
        #expect(!page.contains(NoteAsset.diagrams.rawValue))
    }

    @Test func loadsTheHighlighterAndMermaidBeforeItsScriptWhenTheNoteNeedsThem() throws {
        let page = NotePage.html(markdown: codeAndDiagram, accent: systemBlue)
        let highlighter = try #require(page.range(of: "<script src=\"todz-note:///highlight.min.js\"></script>")).lowerBound
        let diagrams = try #require(page.range(of: "<script src=\"todz-note:///mermaid.min.js\"></script>")).lowerBound
        let script = try #require(page.range(of: "<script src=\"todz-note:///note.js\"></script>")).lowerBound
        #expect(highlighter < diagrams)
        #expect(diagrams < script)
    }

    @Test func loadsTheHighlighterWithoutMermaidForCodeAlone() {
        let page = NotePage.html(markdown: "```\nplain code\n```", accent: systemBlue)
        #expect(page.contains(NoteAsset.highlighter.rawValue))
        #expect(!page.contains(NoteAsset.diagrams.rawValue))
    }

    @Test func doesNotLoadMermaidForAnEscapedLookAlike() {
        let page = NotePage.html(markdown: "Write `<code class=\"language-mermaid\">` to draw.", accent: systemBlue)
        #expect(!page.contains(NoteAsset.diagrams.rawValue))
    }

    @Test func carriesTheAccentAsACSSVariable() {
        let page = NotePage.html(markdown: "Plain words.", accent: systemBlue)
        #expect(page.contains("<style>:root { --accent: #007AFF; }</style>"))
    }

    @Test func placesTheRenderedNoteInTheBody() {
        let page = NotePage.html(markdown: "# Plan", accent: systemBlue)
        #expect(page.contains("<body>\n<h1>Plan</h1>"))
    }

    @Test func addsNoAddressOutsideItsOwnScheme() {
        let page = NotePage.html(markdown: codeAndDiagram, accent: systemBlue)
        let addresses = page.matches(of: /(?:src|href)="([^"]*)"/).map { String($0.output.1) }
        #expect(addresses.allSatisfy { $0.hasPrefix("\(NoteAsset.scheme):///") })
        #expect(addresses.count == 4)
    }

    @Test func servesEachAssetWithItsMediaType() {
        #expect(NoteAsset.stylesheet.mediaType == "text/css")
        #expect(NoteAsset.script.mediaType == "text/javascript")
        #expect(NoteAsset(rawValue: "../secrets") == nil)
    }
}
