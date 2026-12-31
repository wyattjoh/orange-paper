import Foundation

nonisolated struct Story: Identifiable, Hashable, Codable, Sendable {
    let id: Int
    let title: String
    /// Missing for text posts such as Ask HN.
    let url: URL?
    let text: AttributedString?
    let author: String
    let points: Int
    let postedAt: Date
    let commentCount: Int
    /// The top-level comments, best first.
    let threadIDs: [Comment.ID]

    var domain: String? {
        guard let host = url?.host() else { return nil }
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }

    var kind: StoryKind? { StoryKind(title: title) }

    /// The title to show beside a `StoryKindLabel`.
    var headline: String { kind?.headline(from: title) ?? title }
}

nonisolated struct Comment: Identifiable, Hashable, Sendable {
    let id: Int
    let author: String
    let text: AttributedString
    let postedAt: Date
    let replies: [Comment]

    /// Stands in for the author and text of a comment that's gone but still has replies.
    static let deleted = "[deleted]"

    var treeIDs: [Comment.ID] {
        [id] + replies.flatMap(\.treeIDs)
    }

    var descendantCount: Int {
        replies.reduce(0) { $0 + 1 + $1.descendantCount }
    }
}

extension Date {
    var shortAge: String {
        let years = Int(-timeIntervalSinceNow / (365.25 * 24 * 3600))
        // `Duration` has no unit longer than weeks.
        if years > 0 { return String(localized: "\(years)y", comment: "Age in years, abbreviated") }
        return Duration.seconds(max(-timeIntervalSinceNow, 60))
            .formatted(.units(allowed: [.days, .hours, .minutes], width: .narrow, maximumUnitCount: 1))
    }
}
