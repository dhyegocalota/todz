import Testing
@testable import TodzKit

private let unsafeLinks = ["javascript:alert(1)", "file:///etc/hosts", "vbscript:msgbox(1)", "data:text/html,hello"]

@Suite struct NoteHTMLTests {
    @Test func rendersHeadingsEmphasisAndLinks() {
        let html = NoteHTML.body(markdown: "# Plan\n\nShip **today** with [the site](https://todz.app).")
        #expect(html.contains("<h1>Plan</h1>"))
        #expect(html.contains("<strong>today</strong>"))
        #expect(html.contains("<a href=\"https://todz.app\">the site</a>"))
    }

    @Test func rendersTaskCheckboxesReadOnly() {
        let html = NoteHTML.body(markdown: "- [ ] Draft\n- [x] Review")
        #expect(html.contains("<li><input type=\"checkbox\" disabled=\"\" /> Draft</li>"))
        #expect(html.contains("<li><input type=\"checkbox\" checked=\"\" disabled=\"\" /> Review</li>"))
    }

    @Test func rendersTables() {
        let html = NoteHTML.body(markdown: "| Step | Owner |\n|------|-------|\n| Draft | Ana |")
        #expect(html.contains("<th>Step</th>"))
        #expect(html.contains("<td>Ana</td>"))
    }

    @Test func rendersFencedCodeWithItsLanguage() {
        let html = NoteHTML.body(markdown: "```swift\nlet answer = 42\n```")
        #expect(html.contains("<pre><code class=\"language-swift\">let answer = 42\n</code></pre>"))
    }

    @Test func keepsAMermaidBlockAsEscapedCodeForThePage() {
        let html = NoteHTML.body(markdown: "```mermaid\nflowchart LR\n  A --> B\n```")
        #expect(html.contains("<code class=\"language-mermaid\">flowchart LR\n  A --&gt; B\n</code>"))
    }

    @Test func rendersStrikethroughAndAutolinks() {
        let html = NoteHTML.body(markdown: "~~old~~ see https://todz.app")
        #expect(html.contains("<del>old</del>"))
        #expect(html.contains("<a href=\"https://todz.app\">https://todz.app</a>"))
    }

    @Test func rendersAnImageByURL() {
        let html = NoteHTML.body(markdown: "![the screen](https://todz.app/screen.png)")
        #expect(html.contains("<img src=\"https://todz.app/screen.png\" alt=\"the screen\" />"))
    }

    @Test func rendersFootnotes() {
        let html = NoteHTML.body(markdown: "Shipped in 0.3[^1].\n\n[^1]: See the release notes.")
        #expect(html.contains("<section class=\"footnotes\""))
        #expect(!html.contains("[^1]"))
    }

    @Test func dropsRawHTML() {
        let html = NoteHTML.body(markdown: "Hi <script>alert(1)</script>\n\n<img src=x onerror=alert(1)>\n\n<iframe src=\"https://evil.test\"></iframe>")
        #expect(!html.contains("<script"))
        #expect(!html.contains("onerror"))
        #expect(!html.contains("<iframe"))
        #expect(html.contains("<!-- raw HTML omitted -->"))
    }

    @Test(arguments: unsafeLinks)
    func emptiesAnUnsafeLink(link: String) {
        let html = NoteHTML.body(markdown: "[open](\(link))")
        #expect(html.contains("<a href=\"\">open</a>"))
    }

    @Test func escapesTextThatLooksLikeMarkup() {
        let html = NoteHTML.body(markdown: "`<b>` and 5 > 3 & \"quoted\"")
        #expect(html.contains("<code>&lt;b&gt;</code> and 5 &gt; 3 &amp; &quot;quoted&quot;"))
    }
}
