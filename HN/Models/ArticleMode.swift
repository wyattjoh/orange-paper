import Foundation

/// How the app shows a story's article.
enum ArticleMode: String, CaseIterable, Identifiable {
    case reader, web

    static let key = "articleMode"

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .reader: "Reader"
        case .web: "Web Page"
        }
    }
}
