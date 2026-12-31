import Foundation

/// Reads the small set of HTML that Hacker News uses in posts: paragraphs, italics, links and code.
nonisolated enum PostText {
    static func attributed(from html: String) -> AttributedString {
        var result = AttributedString()
        var link: URL?
        var isItalic = false
        var isCode = false
        var rest = html[...]

        func append(_ text: String) {
            guard !text.isEmpty else { return }
            var run = AttributedString(text)
            run.link = link
            if isCode {
                run.inlinePresentationIntent = .code
            } else if isItalic {
                run.inlinePresentationIntent = .emphasized
            }
            result += run
        }

        while let open = rest.firstIndex(of: "<") {
            append(unescape(rest[..<open]))
            guard let close = rest[open...].firstIndex(of: ">") else {
                rest = rest[open...]
                break
            }
            let tag = rest[rest.index(after: open)..<close]
            rest = rest[rest.index(after: close)...]
            switch tag.prefix(while: { $0 != " " }).lowercased() {
            case "p": if !result.characters.isEmpty { append("\n\n") }
            case "i": isItalic = true
            case "/i": isItalic = false
            case "code": isCode = true
            case "/code": isCode = false
            case "a": link = address(in: tag)
            case "/a": link = nil
            default: break
            }
        }
        append(unescape(rest))

        while let last = result.characters.last, last.isWhitespace {
            result.characters.removeLast()
        }
        return result
    }

    private static func address(in tag: Substring) -> URL? {
        guard let start = tag.range(of: "href=\"")?.upperBound else { return nil }
        return URL(string: unescape(tag[start...].prefix { $0 != "\"" }))
    }

    private static let named = [
        "amp": "&", "lt": "<", "gt": ">", "quot": "\"", "apos": "'", "nbsp": "\u{A0}",
    ]

    private static func unescape(_ text: Substring) -> String {
        var result = ""
        var rest = text
        while let ampersand = rest.firstIndex(of: "&") {
            result += rest[..<ampersand]
            rest = rest[ampersand...]
            guard let end = rest.prefix(12).firstIndex(of: ";"),
                let character = character(for: rest[rest.index(after: ampersand)..<end])
            else {
                result.append(rest.removeFirst())
                continue
            }
            result += character
            rest = rest[rest.index(after: end)...]
        }
        return result + rest
    }

    private static func character(for entity: Substring) -> String? {
        guard entity.hasPrefix("#") else { return named[String(entity)] }
        let digits = entity.dropFirst()
        let code = digits.lowercased().hasPrefix("x") ? UInt32(digits.dropFirst(), radix: 16) : UInt32(digits)
        return code.flatMap(Unicode.Scalar.init).map { String(Character($0)) }
    }
}
