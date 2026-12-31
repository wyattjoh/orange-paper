import Foundation

/// The official Hacker News API, https://github.com/HackerNews/API.
nonisolated struct HackerNews: StorySource {
    private static let root = URL(string: "https://hacker-news.firebaseio.com/v0")!

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func storyIDs(in feed: Feed) async throws -> [Story.ID] {
        guard let list = feed.listName else { return [] }
        return try await get(list)
    }

    func stories(_ ids: [Story.ID]) async throws -> [Story] {
        var stories: [Story] = []
        try await forEachInOrder(ids, limit: 15) {
            try await item($0).flatMap(Story.init)
        } body: {
            if let story = $0 { stories.append(story) }
        }
        return stories
    }

    func thread(_ id: Comment.ID) async throws -> Comment? {
        guard let item = try await item(id) else { return nil }
        var replies: [Comment] = []
        try await forEachInOrder(item.kids ?? [], limit: 15) {
            try await thread($0)
        } body: {
            if let reply = $0 { replies.append(reply) }
        }
        return Comment(item, replies: replies)
    }

    /// The API answers `null` for items it doesn't have.
    private func item(_ id: Int) async throws -> Item? {
        try await get("item/\(id)")
    }

    private func get<Value: Decodable>(_ path: String) async throws -> Value {
        var request = URLRequest(url: Self.root.appending(path: "\(path).json"))
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.timeoutInterval = 20
        let (data, response) = try await session.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        return try decoder.decode(Value.self, from: data)
    }
}

/// A story or a comment as the API sends it. Almost everything can be missing.
private nonisolated struct Item: Decodable {
    let id: Int
    let by: String?
    let time: Date?
    let title: String?
    let url: String?
    let text: String?
    let score: Int?
    let descendants: Int?
    let kids: [Int]?
    let deleted: Bool?
    let dead: Bool?

    var isGone: Bool { deleted == true || dead == true }
}

extension Story {
    fileprivate nonisolated init?(_ item: Item) {
        guard !item.isGone, let title = item.title else { return nil }
        self.init(
            id: item.id,
            title: title,
            url: item.url.flatMap(URL.init(string:)),
            text: item.text.map(PostText.attributed),
            author: item.by ?? "",
            points: item.score ?? 0,
            postedAt: item.time ?? .now,
            commentCount: item.descendants ?? 0,
            threadIDs: item.kids ?? []
        )
    }
}

extension Comment {
    /// Deleted comments stay only to hold up their replies.
    fileprivate nonisolated init?(_ item: Item, replies: [Comment]) {
        guard !item.isGone || !replies.isEmpty else { return nil }
        self.init(
            id: item.id,
            author: item.isGone ? Comment.deleted : item.by ?? "",
            text: item.isGone
                ? AttributedString(Comment.deleted) : PostText.attributed(from: item.text ?? ""),
            postedAt: item.time ?? .now,
            replies: replies
        )
    }
}

extension Feed {
    fileprivate nonisolated var listName: String? {
        switch self {
        case .top: "topstories"
        case .new: "newstories"
        case .best: "beststories"
        case .ask: "askstories"
        case .show: "showstories"
        case .saved: nil
        }
    }
}
