import SwiftUI

/// Closed, a single stack. Open and wide, the list sits beside the comments. Open and tall,
/// the system slides the list over the comments, so it closes once a story is picked.
struct RootView: View {
    @Bindable var model: ReaderModel

    @State private var columnVisibility: NavigationSplitViewVisibility = .all
    @State private var isWide = false
    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            StoryListView(model: model, isPanel: sizeClass == .regular)
                // One width, because a resizable column can be dragged across the screen from the edge
                // even while it's hidden.
                .navigationSplitViewColumnWidth(330)
        } detail: {
            NavigationStack(path: $model.detailPath) {
                // The paper stays put while stories cross-fade over it, so no edges show.
                ZStack {
                    if let story = model.selectedStory {
                        CommentsView(model: model, story: story)
                            .id(story.id)
                            .transition(.opacity)
                            .navigationDestination(for: DetailRoute.self) { _ in
                                if let url = story.url {
                                    ArticleView(
                                        title: story.headline, url: url, domain: story.domain,
                                        mode: model.articleMode
                                    )
                                }
                            }
                    } else {
                        ContentUnavailableView {
                            Label("Pick a story", systemImage: "bubble.left.and.bubble.right")
                                .appFont(.title2, weight: .bold)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .transition(.opacity)
                    }
                }
                .paperBackground()
            }
            .background {
                // Upright, the list is meant to slide over the comments, as the system's swipe does.
                // With an article open, the swipe goes back to the comments instead.
                SidebarSwipe(
                    isEnabled: sizeClass == .regular && isWide && columnVisibility == .detailOnly
                        && model.detailPath.isEmpty
                ) {
                    withAnimation { columnVisibility = .all }
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
        .animation(.smooth(duration: 0.3), value: model.selectedStoryID)
        .onGeometryChange(for: Bool.self) { proxy in
            proxy.size.width > proxy.size.height
        } action: { isWide in
            self.isWide = isWide
            updateColumns()
        }
        .onChange(of: sizeClass) { updateColumns() }
        .onOpenURL { url in Task { await model.open(url) } }
        .onChange(of: model.selectedStoryID) {
            // Leaves the list alone when it isn't covering anything, even if it was hidden by hand.
            if !isWide { withAnimation { updateColumns() } }
        }
    }

    private func updateColumns() {
        // Closed, there's one column and nothing to hide. Hiding the list there would keep it
        // hidden after unfolding.
        let isListInTheWay = sizeClass == .regular && !isWide && model.selectedStoryID != nil
        columnVisibility = isListInTheWay ? .detailOnly : .all
    }
}

#Preview {
    RootView(model: ReaderModel(source: SampleSource()))
        .preferredColorScheme(.dark)
}
