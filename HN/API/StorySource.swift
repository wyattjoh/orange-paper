import Foundation

/// Where stories and comments come from: Hacker News itself, or samples in previews.
nonisolated protocol StorySource: Sendable {
    /// Every story in a feed, best first. `Feed.saved` lives on the device, so it has none here.
    func storyIDs(in feed: Feed) async throws -> [Story.ID]
    /// Keeps the order of `ids`, leaving out stories that are gone.
    func stories(_ ids: [Story.ID]) async throws -> [Story]
    /// A comment with all of its replies, or nil when there's nothing left to show.
    func thread(_ id: Comment.ID) async throws -> Comment?
}

extension StorySource {
    /// Whole threads in ranked order, each one as soon as it and those before it are ready.
    nonisolated func threads(_ ids: [Comment.ID]) -> AsyncThrowingStream<Comment, any Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    try await forEachInOrder(ids, limit: 8) {
                        try await thread($0)
                    } body: {
                        if let thread = $0 { continuation.yield(thread) }
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}

/// Runs `transform` on up to `limit` elements at once and hands over the results in order.
nonisolated func forEachInOrder<Element: Sendable, Result: Sendable>(
    _ elements: [Element], limit: Int,
    transform: @escaping @Sendable (Element) async throws -> Result,
    body: (Result) -> Void
) async throws {
    try await withThrowingTaskGroup(of: (Int, Result).self) { group in
        var started = 0
        func startNext() {
            guard started < elements.count else { return }
            let index = started
            started += 1
            group.addTask { (index, try await transform(elements[index])) }
        }
        for _ in 0..<limit { startNext() }

        var waiting: [Int: Result] = [:]
        var next = 0
        while let (index, result) = try await group.next() {
            waiting[index] = result
            while let ready = waiting.removeValue(forKey: next) {
                body(ready)
                next += 1
            }
            startNext()
        }
    }
}
