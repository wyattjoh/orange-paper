/// Feeds previews with invented stories.
nonisolated struct SampleSource: StorySource {
    func storyIDs(in feed: Feed) async throws -> [Story.ID] {
        switch feed {
        case .ask: SampleData.stories.filter { $0.kind == .ask }.map(\.id)
        case .show: SampleData.stories.filter { $0.kind == .show }.map(\.id)
        default: SampleData.stories.map(\.id)
        }
    }

    func stories(_ ids: [Story.ID]) async throws -> [Story] {
        ids.compactMap { id in SampleData.stories.first { $0.id == id } }
    }

    func thread(_ id: Comment.ID) async throws -> Comment? {
        SampleData.threads[id]
    }
}
