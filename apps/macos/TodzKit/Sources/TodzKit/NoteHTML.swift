import cmark_gfm
import Foundation

public enum NoteHTML {
    public static func body(markdown: String) -> String {
        NoteParser.parsed(markdown: markdown) { document, extensions in
            guard let rendered = cmark_render_html(document, NoteParser.options, extensions) else { fatalError("cmark could not allocate the HTML") }
            defer { free(rendered) }
            return String(cString: rendered)
        }
    }
}
