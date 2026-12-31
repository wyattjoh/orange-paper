import Foundation
import Observation
import WidgetKit

enum DetailRoute: Hashable {
    case article
}

/// The comments on a story, as far as they've loaded.
struct Discussion {
    var comments: [Comment] = []
    /// The comments the reader's filter lets through.
    var visibleComments: [Comment] = []
    var isLoading = false
    var hasFailed = false
    /// Set once every comment is in.
    var loadedAt: Date?
}

/// Reading position lives here, not in the views, so folding the phone never loses it.
@Observable
final class ReaderModel {
    var feed: Feed = .top
    var selectedStoryID: Story.ID? {
        didSet {
            guard selectedStoryID != oldValue else { return }
            detailPath = []
            if let selectedStoryID { readStoryIDs.insert(selectedStoryID) }
        }
    }
    var detailPath: [DetailRoute] = []
    private(set) var readStoryIDs: Set<Story.ID> = []
    private(set) var collapsedCommentIDs: Set<Comment.ID> = []

    /// Most recently saved first.
    private(set) var bookmarkedStoryIDs: [Story.ID] {
        didSet {
            bookmarkStore.save(bookmarkedStoryIDs)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    var articleMode: ArticleMode {
        didSet { SharedDefaults.store.set(articleMode.rawValue, forKey: ArticleMode.key) }
    }
    var hasPaperGrain: Bool {
        didSet { SharedDefaults.store.set(hasPaperGrain, forKey: Self.paperGrainKey) }
    }
    var font: AppFont {
        didSet {
            SharedDefaults.store.set(font.rawValue, forKey: AppFont.key)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
    var tint: AppTint {
        didSet {
            SharedDefaults.store.set(tint.rawValue, forKey: AppTint.key)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    var filter: ContentFilter {
        didSet {
            guard filter != oldValue else { return }
            SharedDefaults.store.set(try? JSONEncoder().encode(filter), forKey: ContentFilter.key)
            for id in discussions.keys {
                discussions[id]?.visibleComments = filter.visible(discussions[id]?.comments ?? [])
            }
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    private static let paperGrainKey = "paperGrain"

    /// How far each feed has been read into.
    private struct Listing {
        var ids: [Story.ID]
        var shownCount: Int
        var refreshedAt: Date?
    }

    private static let pageSize = 30
    private static let staleAfter: TimeInterval = 15 * 60

    private var listings: [Feed: Listing] = [:]
    private var knownStories: [Story.ID: Story] = [:]
    private var discussions: [Story.ID: Discussion] = [:]
    private var loadingFeeds: Set<Feed> = []
    private var failedFeeds: Set<Feed> = []

    private let source: any StorySource
    private let bookmarkStore: BookmarkStore

    init(source: any StorySource = HackerNews(), bookmarkStore: BookmarkStore = BookmarkStore()) {
        self.source = source
        self.bookmarkStore = bookmarkStore
        bookmarkedStoryIDs = bookmarkStore.local
        tint = SharedDefaults.tint
        font = SharedDefaults.font
        filter = SharedDefaults.filter
        hasPaperGrain = SharedDefaults.store.object(forKey: Self.paperGrainKey) as? Bool ?? true
        articleMode =
            SharedDefaults.store.string(forKey: ArticleMode.key).flatMap(ArticleMode.init) ?? .reader
    }

    var selectedStory: Story? {
        selectedStoryID.flatMap { knownStories[$0] }
    }

    /// The part of the feed loaded so far, less what the reader has hidden.
    var stories: [Story] {
        loadedStories.filter { story in
            // Saving a story is a clearer wish than muting a word in it.
            feed == .saved ? !filter.isBlocked(story.author) : filter.allows(story)
        }
    }

    private var loadedStories: [Story] {
        guard let listing = listings[feed] else { return [] }
        return shownIDs(of: feed, in: listing).compactMap { knownStories[$0] }
    }

    /// Grows with every page, even one with nothing to show in it.
    var loadedStoryCount: Int { listings[feed]?.shownCount ?? 0 }

    /// Whether stories have loaded but the filter hides them all.
    var isEveryStoryHidden: Bool { !loadedStories.isEmpty && stories.isEmpty }

    var hasMoreStories: Bool {
        guard let listing = listings[feed] else { return false }
        return listing.shownCount < ids(of: feed, in: listing).count
    }

    var isLoadingFeed: Bool { loadingFeeds.contains(feed) }
    var hasFeedFailed: Bool { failedFeeds.contains(feed) }

    /// Shows the feed as it was last seen, then brings it up to date if that was a while ago.
    func openFeed() async {
        let feed = feed
        if listings[feed] == nil {
            let cached = StoryCache.load(feed)
            if !cached.isEmpty {
                remember(cached)
                listings[feed] = Listing(ids: cached.map(\.id), shownCount: cached.count)
            }
        }
        if let refreshedAt = listings[feed]?.refreshedAt, -refreshedAt.timeIntervalSinceNow < Self.staleAfter
        {
            return
        }
        await refresh(feed)
    }

    /// Starts the feed again from its first page.
    func refresh(_ feed: Feed) async {
        await load(feed) {
            let ids = feed == .saved ? bookmarkedStoryIDs : try await source.storyIDs(in: feed)
            let first = try await source.stories(Array(ids.prefix(Self.pageSize)))
            remember(first)
            listings[feed] = Listing(ids: ids, shownCount: Self.pageSize, refreshedAt: .now)
            StoryCache.save(first, for: feed)
        }
    }

    func loadMoreStories() async {
        let feed = feed
        guard let listing = listings[feed], hasMoreStories, listing.refreshedAt != nil else { return }
        await load(feed) {
            let next = ids(of: feed, in: listing).dropFirst(listing.shownCount).prefix(Self.pageSize)
            remember(try await source.stories(Array(next)))
            listings[feed]?.shownCount += Self.pageSize
        }
    }

    /// Loads one thing at a time per feed, and notes whether it worked.
    private func load(_ feed: Feed, _ work: () async throws -> Void) async {
        guard loadingFeeds.insert(feed).inserted else { return }
        defer { loadingFeeds.remove(feed) }
        failedFeeds.remove(feed)
        do {
            try await work()
        } catch {
            if !Task.isCancelled { failedFeeds.insert(feed) }
        }
    }

    private func remember(_ stories: [Story]) {
        for story in stories { knownStories[story.id] = story }
    }

    /// Bookmarks change under the Saved feed, so it always reads the current ones.
    private func ids(of feed: Feed, in listing: Listing) -> [Story.ID] {
        feed == .saved ? bookmarkedStoryIDs : listing.ids
    }

    private func shownIDs(of feed: Feed, in listing: Listing) -> ArraySlice<Story.ID> {
        ids(of: feed, in: listing).prefix(listing.shownCount)
    }

    func discussion(of id: Story.ID) -> Discussion {
        discussions[id] ?? Discussion()
    }

    /// Fills in the comments from the top. A reload keeps the old ones on screen until it's done.
    func loadComments(of id: Story.ID, force: Bool = false) async {
        let previous = discussion(of: id)
        if !force, let loadedAt = previous.loadedAt, -loadedAt.timeIntervalSinceNow < Self.staleAfter {
            return
        }
        let isReload = previous.loadedAt != nil
        discussions[id] = Discussion(
            comments: isReload ? previous.comments : [],
            visibleComments: isReload ? previous.visibleComments : [],
            isLoading: true, loadedAt: previous.loadedAt)
        do {
            let latest = try await source.stories([id])
            remember(latest)
            var comments: [Comment] = []
            for try await thread in source.threads(latest.first?.threadIDs ?? []) {
                comments.append(thread)
                if !isReload {
                    discussions[id]?.comments = comments
                    discussions[id]?.visibleComments += filter.visible([thread])
                }
            }
            try Task.checkCancellation()
            discussions[id] = Discussion(
                comments: comments, visibleComments: filter.visible(comments), loadedAt: .now)
        } catch {
            discussions[id]?.isLoading = false
            discussions[id]?.hasFailed = !Task.isCancelled
        }
    }

    /// The first few threads, for a peek at the discussion.
    func topComments(of story: Story, count: Int) async -> [Comment] {
        let loaded = discussion(of: story.id).visibleComments
        if !loaded.isEmpty { return Array(loaded.prefix(count)) }
        var comments: [Comment] = []
        do {
            for try await thread in source.threads(Array(story.threadIDs.prefix(count))) {
                comments.append(thread)
            }
        } catch {}
        return filter.visible(comments)
    }

    /// Opens a story from a widget link, fetching it first when it isn't in any loaded feed.
    func open(_ url: URL) async {
        guard let id = StoryLink.storyID(from: url) else { return }
        if knownStories[id] == nil {
            guard let stories = try? await source.stories([id]), !stories.isEmpty else { return }
            remember(stories)
        }
        detailPath = []
        selectedStoryID = id
    }

    func block(_ author: String) {
        if selectedStory?.author == author { selectedStoryID = nil }
        filter.block(author)
    }

    func isBookmarked(_ id: Story.ID) -> Bool {
        bookmarkedStoryIDs.contains(id)
    }

    func toggleBookmark(_ id: Story.ID) {
        if let index = bookmarkedStoryIDs.firstIndex(of: id) {
            bookmarkedStoryIDs.remove(at: index)
        } else {
            bookmarkedStoryIDs.insert(id, at: 0)
        }
    }

    /// Follows bookmark changes from the reader's other devices until cancelled.
    func syncBookmarks() async {
        let changes = NotificationCenter.default
            .notifications(named: NSUbiquitousKeyValueStore.didChangeExternallyNotification)
            .map { $0.userInfo?[NSUbiquitousKeyValueStoreChangeReasonKey] as? Int }
        bookmarkStore.cloud.synchronize()
        for await reason in changes {
            guard let remote = bookmarkStore.remote else { continue }
            let resolved = bookmarkStore.resolve(local: bookmarkedStoryIDs, remote: remote, reason: reason)
            guard resolved != bookmarkedStoryIDs else { continue }
            bookmarkedStoryIDs = resolved
            await refresh(.saved)
        }
    }

    func toggleCollapsed(_ id: Comment.ID) {
        if collapsedCommentIDs.remove(id) == nil {
            collapsedCommentIDs.insert(id)
        }
    }

    func areThreadsCollapsed(_ comments: [Comment]) -> Bool {
        comments.allSatisfy { collapsedCommentIDs.contains($0.id) }
    }

    func collapseThreads(_ comments: [Comment]) {
        collapsedCommentIDs.formUnion(comments.map(\.id))
    }

    func expandThreads(_ comments: [Comment]) {
        collapsedCommentIDs.subtract(comments.flatMap(\.treeIDs))
    }
}
