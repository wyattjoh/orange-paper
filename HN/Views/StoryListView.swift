import SwiftUI

struct StoryListView: View {
    @Bindable var model: ReaderModel
    /// Whether the list shares the screen with the comments, and so needs setting apart from them.
    let isPanel: Bool

    @State private var isShowingSettings = false
    @State private var authorToBlock: String?

    var body: some View {
        let stories = model.stories
        List(selection: $model.selectedStoryID) {
            ForEach(Array(stories.enumerated()), id: \.element.id) { index, story in
                StoryRow(
                    rank: index + 1,
                    kind: story.kind,
                    title: story.headline,
                    domain: story.domain,
                    points: story.points,
                    commentCount: story.commentCount,
                    postedAt: story.postedAt,
                    isDimmed: model.readStoryIDs.contains(story.id) && model.selectedStoryID != story.id,
                    isBookmarked: model.isBookmarked(story.id)
                )
                .swipeActions(edge: .trailing) {
                    BookmarkButton(isBookmarked: model.isBookmarked(story.id)) {
                        withAnimation { model.toggleBookmark(story.id) }
                    }
                    .tint(model.tint.color)
                }
                .contextMenu {
                    BookmarkButton(isBookmarked: model.isBookmarked(story.id)) {
                        withAnimation { model.toggleBookmark(story.id) }
                    }
                    if let url = story.url {
                        ShareLink(item: url)
                    }
                    if !story.author.isEmpty {
                        Divider()
                        ModerationButtons(report: PostReport(id: story.id, author: story.author)) {
                            authorToBlock = $0
                        }
                    }
                } preview: {
                    StoryPreview(
                        kind: story.kind, title: story.headline, domain: story.domain,
                        commentCount: min(story.threadIDs.count, 3)
                    ) { await model.topComments(of: story, count: 3) }
                    .tint(model.tint.color)
                    .environment(\.appFont, model.font)
                }
                .listRowInsets(.horizontal, 12)
                .listRowInsets(.vertical, 6)
                .listRowSeparator(.hidden)
                // Rows are opaque by default when closed, which would hide the paper.
                .listRowBackground(
                    Color.primary.opacity(model.selectedStoryID == story.id ? 0.12 : 0)
                )
                .onAppear {
                    // Starts early enough that the next page is usually there on arrival.
                    if index >= stories.count - 10, !model.hasFeedFailed {
                        Task { await model.loadMoreStories() }
                    }
                }
            }
            if !stories.isEmpty || model.isEveryStoryHidden, model.hasMoreStories {
                NextPageRow(hasFailed: model.hasFeedFailed) { await model.loadMoreStories() }
                    .task(id: model.loadedStoryCount) {
                        if !model.hasFeedFailed { await model.loadMoreStories() }
                    }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background {
            if isPanel {
                PanelGlass().ignoresSafeArea()
            }
        }
        .paperBackground()
        .overlay {
            if stories.isEmpty {
                if model.hasFeedFailed {
                    LoadFailure(title: "Can't load stories") { await model.refresh(model.feed) }
                } else if model.feed == .saved, !model.isLoadingFeed {
                    ContentUnavailableView {
                        Label("No saved stories", systemImage: "bookmark")
                            .appFont(.title2, weight: .bold)
                    }
                    .transition(.blurReplace)
                } else if model.isEveryStoryHidden {
                    // While there are more pages, the list's own last row shows the progress.
                    if !model.hasMoreStories {
                        ContentUnavailableView {
                            Label("Every story here is hidden", systemImage: "eye.slash")
                                .appFont(.title2, weight: .bold)
                        }
                    }
                } else {
                    ProgressView()
                }
            }
        }
        .animation(.smooth, value: stories.isEmpty)
        .blockAlert(for: $authorToBlock) { author in withAnimation { model.block(author) } }
        .refreshable { await model.refresh(model.feed) }
        .task(id: model.feed) { await model.openFeed() }
        .appTitle(Text(model.feed.title))
        .sheet(isPresented: $isShowingSettings) {
            SettingsView(
                tint: $model.tint, font: $model.font, hasPaperGrain: $model.hasPaperGrain,
                articleMode: $model.articleMode, filter: $model.filter
            )
            .tint(model.tint.color)
            .presentationDetents([.medium, .large])
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Settings", systemImage: "gearshape") { isShowingSettings = true }
            }
            ToolbarItem(placement: .topBarTrailing) {
                FeedMenu(feed: $model.feed.animation(.smooth))
            }
        }
    }
}

/// The end of the loaded stories, while the next ones are on their way.
private struct NextPageRow: View {
    let hasFailed: Bool
    let load: () async -> Void

    var body: some View {
        Group {
            if hasFailed {
                Button("Try Again") { Task { await load() } }
                    .appFont(.body)
            } else {
                ProgressView()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

private struct FeedMenu: View {
    @Binding var feed: Feed

    var body: some View {
        Menu("Feed", systemImage: feed.symbol) {
            Picker("Feed", selection: $feed) {
                ForEach(Feed.allCases) { feed in
                    Label(feed.title, systemImage: feed.symbol)
                }
            }
        }
    }
}
