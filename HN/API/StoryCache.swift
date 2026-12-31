import Foundation

/// The last stories seen in each feed, shared with the widgets so both have something to show
/// straight away and when offline.
nonisolated enum StoryCache {
    private static let limit = 30

    static func load(_ feed: Feed) -> [Story] {
        guard let url = url(for: feed), let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([Story].self, from: data)) ?? []
    }

    static func save(_ stories: [Story], for feed: Feed) {
        guard let url = url(for: feed), let data = try? JSONEncoder().encode(Array(stories.prefix(limit)))
        else { return }
        try? data.write(to: url, options: .atomic)
    }

    private static func url(for feed: Feed) -> URL? {
        FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: "group.dev.wyattjoh.hn")?
            .appending(path: "stories-\(feed.rawValue).json")
    }
}
