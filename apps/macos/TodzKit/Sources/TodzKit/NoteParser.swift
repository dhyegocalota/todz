import cmark_gfm
import cmark_gfm_extensions

private let extensionNames = ["table", "strikethrough", "autolink", "tasklist", "tagfilter"]

enum NoteParser {
    static let options = CMARK_OPT_DEFAULT | CMARK_OPT_VALIDATE_UTF8 | CMARK_OPT_FOOTNOTES

    static func parsed<Result>(
        markdown: String,
        read: (_ document: UnsafeMutablePointer<cmark_node>, _ extensions: UnsafeMutablePointer<cmark_llist>?) -> Result
    ) -> Result {
        cmark_gfm_core_extensions_ensure_registered()
        guard let parser = cmark_parser_new(options) else { fatalError("cmark could not allocate a parser") }
        defer { cmark_parser_free(parser) }
        extensionNames.compactMap { cmark_find_syntax_extension($0) }.forEach { cmark_parser_attach_syntax_extension(parser, $0) }
        cmark_parser_feed(parser, markdown, markdown.utf8.count)
        guard let document = cmark_parser_finish(parser) else { fatalError("cmark could not allocate a document") }
        defer { cmark_node_free(document) }
        return read(document, cmark_parser_get_syntax_extensions(parser))
    }
}
