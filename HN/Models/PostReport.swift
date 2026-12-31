import Foundation

/// A complaint about a post, addressed to the people who moderate Hacker News.
struct PostReport {
    let id: Int
    let author: String

    /// The post on Hacker News, where members can also flag it.
    var page: URL {
        URL(string: "https://news.ycombinator.com/item?id=\(id)")!
    }

    var email: URL {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = "hn@ycombinator.com"
        components.queryItems = [
            URLQueryItem(name: "subject", value: String(localized: "Reporting a post by \(author)")),
            URLQueryItem(
                name: "body",
                value: String(localized: "I'd like to report this post:") + "\n\(page.absoluteString)\n\n"
                    + String(localized: "Reason:") + " "),
        ]
        return components.url ?? page
    }
}
