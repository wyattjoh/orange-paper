import SwiftUI

@main
struct HNApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var model = ReaderModel()

    var body: some Scene {
        WindowGroup {
            RootView(model: model)
                .tint(model.tint.color)
                .environment(\.appFont, model.font)
                .environment(\.hasPaperGrain, model.hasPaperGrain)
                .task { await model.syncBookmarks() }
        }
        .onChange(of: scenePhase) {
            switch scenePhase {
            case .active: Task { await model.openFeed() }
            case .background: BackgroundRefresh.schedule()
            default: break
            }
        }
        .backgroundTask(.appRefresh(BackgroundRefresh.identifier)) {
            await BackgroundRefresh.run()
        }
    }
}
