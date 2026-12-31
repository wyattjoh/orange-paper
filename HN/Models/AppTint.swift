import SwiftUI

enum AppTint: String, CaseIterable, Identifiable {
    case orange, red, pink, purple, indigo, blue, teal, green

    static let key = "tint"

    var id: Self { self }

    var color: Color {
        switch self {
        case .orange: Color("AccentColor")
        case .red: .red
        case .pink: .pink
        case .purple: .purple
        case .indigo: .indigo
        case .blue: .blue
        case .teal: .teal
        case .green: .green
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .orange: "Orange"
        case .red: "Red"
        case .pink: "Pink"
        case .purple: "Purple"
        case .indigo: "Indigo"
        case .blue: "Blue"
        case .teal: "Teal"
        case .green: "Green"
        }
    }
}

/// Settings the app and its widgets both read.
enum SharedDefaults {
    static var store: UserDefaults { UserDefaults(suiteName: "group.dev.wyattjoh.hn") ?? .standard }

    static var tint: AppTint {
        store.string(forKey: AppTint.key).flatMap(AppTint.init) ?? .orange
    }

    static var font: AppFont {
        store.string(forKey: AppFont.key).flatMap(AppFont.init) ?? .sans
    }

    static var filter: ContentFilter {
        store.data(forKey: ContentFilter.key)
            .flatMap { try? JSONDecoder().decode(ContentFilter.self, from: $0) } ?? ContentFilter()
    }

    static let bookmarksKey = "bookmarkedStoryIDs"

    static var bookmarks: [Story.ID] {
        store.array(forKey: bookmarksKey) as? [Story.ID] ?? []
    }
}
