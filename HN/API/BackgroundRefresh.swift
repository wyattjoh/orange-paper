import BackgroundTasks
import WidgetKit

/// Fetches the front page now and then while the app is closed, so it opens with fresh stories.
/// The system decides when this really runs, based on how often the app is used.
nonisolated enum BackgroundRefresh {
    static let identifier = "dev.wyattjoh.hn.refresh"

    static func schedule() {
        let request = BGAppRefreshTaskRequest(identifier: identifier)
        request.earliestBeginDate = .now.addingTimeInterval(30 * 60)
        BGTaskScheduler.shared.submitTaskRequest(request) { _ in }
    }

    static func run(source: some StorySource = HackerNews()) async {
        schedule()
        guard let ids = try? await source.storyIDs(in: .top),
            let stories = try? await source.stories(Array(ids.prefix(30)))
        else { return }
        StoryCache.save(stories, for: .top)
        WidgetCenter.shared.reloadAllTimelines()
    }
}
