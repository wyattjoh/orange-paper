import Foundation

/// The `hn://story/<id>` links widgets use to open a story's comments.
enum StoryLink {
    static func url(for id: Story.ID) -> URL {
        URL(string: "hn://story/\(id)")!
    }

    static func storyID(from url: URL) -> Story.ID? {
        guard url.scheme == "hn", url.host() == "story" else { return nil }
        return Int(url.lastPathComponent)
    }
}
