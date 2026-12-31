import WidgetKit

struct StoriesEntry: TimelineEntry {
    let date: Date
    let feed: Feed
    let stories: [Story]
    /// Which story the single-story sizes show.
    let leadIndex: Int
    var tint = SharedDefaults.tint
    var font = SharedDefaults.font

    var lead: (rank: Int, story: Story)? {
        guard stories.indices.contains(leadIndex) else { return nil }
        return (leadIndex + 1, stories[leadIndex])
    }
}

struct StoriesProvider: AppIntentTimelineProvider {
    private static let rotation = 5
    private static let minutesPerStory = 15
    /// As many as the largest size shows.
    private static let storyCount = 6

    func placeholder(in context: Context) -> StoriesEntry {
        StoriesEntry(date: .now, feed: .top, stories: SampleData.stories, leadIndex: 0)
    }

    func snapshot(for configuration: SelectFeedIntent, in context: Context) async -> StoriesEntry {
        let feed = configuration.feed.feed
        return StoriesEntry(date: .now, feed: feed, stories: await stories(in: feed), leadIndex: 0)
    }

    /// Single-story sizes step through the first few stories, then the feed is fetched again.
    func timeline(for configuration: SelectFeedIntent, in context: Context) async -> Timeline<StoriesEntry> {
        let feed = configuration.feed.feed
        let stories = await stories(in: feed)
        let interval = Double(Self.minutesPerStory) * 60
        let entries = (0..<max(min(Self.rotation, stories.count), 1)).map { index in
            StoriesEntry(
                date: .now.addingTimeInterval(Double(index) * interval), feed: feed, stories: stories,
                leadIndex: index)
        }
        return Timeline(
            entries: entries, policy: .after(entries[entries.count - 1].date.addingTimeInterval(interval)))
    }

    /// Falls back to what the app last saw when Hacker News can't be reached.
    private func stories(in feed: Feed) async -> [Story] {
        let source = HackerNews()
        do {
            let ids = feed == .saved ? SharedDefaults.bookmarks : try await source.storyIDs(in: feed)
            // Hidden stories leave gaps, so this fetches some to spare.
            let count = SharedDefaults.filter.isEmpty ? Self.storyCount : Self.storyCount * 3
            return visible(try await source.stories(Array(ids.prefix(count))), in: feed)
        } catch {
            return visible(StoryCache.load(feed), in: feed)
        }
    }

    private func visible(_ stories: [Story], in feed: Feed) -> [Story] {
        let filter = SharedDefaults.filter
        return stories.filter { feed == .saved ? !filter.isBlocked($0.author) : filter.allows($0) }
    }
}
