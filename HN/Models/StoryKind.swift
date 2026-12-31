import Foundation

/// The kinds of post Hacker News marks with a title prefix, such as "Ask HN: ...".
nonisolated enum StoryKind: String, CaseIterable {
    case ask = "Ask HN"
    case show = "Show HN"
    case tell = "Tell HN"
    case launch = "Launch HN"

    init?(title: String) {
        guard let kind = Self.allCases.first(where: { title.hasPrefix($0.rawValue) }) else { return nil }
        self = kind
    }

    /// The title without its prefix, for places that show the kind on its own.
    func headline(from title: String) -> String {
        let headline = title.dropFirst(rawValue.count).drop { ":–—- ".contains($0) }
        return headline.isEmpty ? title : String(headline)
    }
}
