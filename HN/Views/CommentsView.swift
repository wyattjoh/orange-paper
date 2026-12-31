import SwiftUI

struct CommentsView: View {
    let model: ReaderModel
    let story: Story

    @State private var position = ScrollPosition(idType: Int.self)
    @State private var highlightedID: Comment.ID?
    @State private var authorToBlock: String?

    var body: some View {
        let discussion = model.discussion(of: story.id)
        let lines = CommentThread.lines(
            for: discussion.visibleComments, by: story.author, collapsed: model.collapsedCommentIDs)
        let nextThread = CommentThread.nextThread(after: position.viewID(type: Int.self), in: lines)
        let isAllCollapsed = !lines.isEmpty && model.areThreadsCollapsed(discussion.visibleComments)

        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                StoryHeader(
                    kind: story.kind,
                    title: story.headline,
                    domain: story.domain,
                    text: story.text,
                    author: story.author,
                    points: story.points,
                    postedAt: story.postedAt
                )
                .contextMenu {
                    if !story.author.isEmpty {
                        ModerationButtons(report: PostReport(id: story.id, author: story.author)) {
                            authorToBlock = $0
                        }
                    }
                }
                .id(story.id)
                ForEach(lines) { line in
                    CommentRow(
                        line: line, hasDivider: line.ancestors.isEmpty && line.id != lines.first?.id
                    ) {
                        toggle($0, in: lines)
                    } onBlock: {
                        authorToBlock = $0
                    }
                    .background(.tint.opacity(highlightedID == line.id ? 0.18 : 0))
                    .transition(.offset(y: -12).combined(with: .opacity))
                }
                if discussion.isLoading, discussion.loadedAt == nil {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(24)
                } else if discussion.hasFailed {
                    LoadFailure(title: "Can't load comments") {
                        await model.loadComments(of: story.id, force: true)
                    }
                    .padding(.vertical, 24)
                } else if lines.isEmpty, discussion.loadedAt != nil {
                    Text("No comments yet")
                        .appFont(.body)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(24)
                }
            }
            .scrollTargetLayout()
        }
        .scrollPosition($position, anchor: .top)
        .paperBackground()
        .blockAlert(for: $authorToBlock) { author in withAnimation { model.block(author) } }
        .task { await model.loadComments(of: story.id) }
        .refreshable { await model.loadComments(of: story.id, force: true) }
        .task(id: highlightedID) {
            guard highlightedID != nil else { return }
            try? await Task.sleep(for: .seconds(0.7))
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.6)) { highlightedID = nil }
        }
        .sensoryFeedback(.selection, trigger: model.collapsedCommentIDs)
        .sensoryFeedback(.impact(weight: .light), trigger: highlightedID) { _, id in id != nil }
        .appTitle(Text("\(story.commentCount) comments"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                BookmarkButton(isBookmarked: model.isBookmarked(story.id)) {
                    model.toggleBookmark(story.id)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(
                    isAllCollapsed ? "Expand all" : "Collapse all",
                    systemImage: isAllCollapsed ? "rectangle.expand.vertical" : "rectangle.compress.vertical"
                ) {
                    withAnimation(.snappy) {
                        if isAllCollapsed {
                            model.expandThreads(discussion.visibleComments)
                        } else {
                            model.collapseThreads(discussion.visibleComments)
                        }
                    }
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Next thread", systemImage: "chevron.down") {
                    guard let nextThread else { return }
                    withAnimation(.smooth) {
                        position.scrollTo(id: nextThread, anchor: .top)
                        highlightedID = nextThread
                    }
                }
                .disabled(nextThread == nil)
            }
            if story.url != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Read article", systemImage: "doc.text") {
                        model.detailPath.append(.article)
                    }
                    .buttonStyle(.glassProminent)
                }
            }
        }
    }

    /// Keeps the collapsed comment on screen when its start had already scrolled off the top.
    private func toggle(_ id: Comment.ID, in lines: [CommentLine]) {
        let isCollapsing = !model.collapsedCommentIDs.contains(id)
        let top = lines.firstIndex { $0.id == position.viewID(type: Int.self) }
        let target = lines.firstIndex { $0.id == id }
        withAnimation(.snappy) {
            model.toggleCollapsed(id)
            if isCollapsing, let top, let target, target <= top {
                position.scrollTo(id: id, anchor: .top)
            }
        }
    }
}

private struct StoryHeader: View {
    let kind: StoryKind?
    let title: String
    let domain: String?
    let text: AttributedString?
    let author: String
    let points: Int
    let postedAt: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if kind != nil || domain != nil {
                HStack(spacing: 8) {
                    if let kind {
                        StoryKindLabel(kind: kind)
                    }
                    if let domain {
                        Text(domain)
                            .appFont(.subheadline)
                            .foregroundStyle(.tint)
                    }
                }
            }
            Text(title)
                .appFont(.title2, weight: .bold)
                .accessibilityAddTraits(.isHeader)
            if let text {
                Text(text)
                    .appFont(.body)
            }
            HStack(spacing: 12) {
                Label(points.formatted(), systemImage: "arrow.up")
                    .accessibilityLabel("\(points) points")
                Text(author)
                Text(postedAt.shortAge)
            }
            .labelStyle(CompactLabelStyle())
            .appFont(.footnote)
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { HeaderGlass() }
    }
}

#Preview {
    NavigationStack {
        CommentsView(
            model: ReaderModel(source: SampleSource()), story: SampleData.stories[0])
    }
    .preferredColorScheme(.dark)
}
