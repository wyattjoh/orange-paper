import AppIntents
import WidgetKit

struct SelectFeedIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "Choose Feed"

    @Parameter(title: "Feed", default: .top)
    var feed: WidgetFeed
}

/// The App Intents face of `Feed`, which lets the widget editor list the choices.
enum WidgetFeed: String, AppEnum {
    case top, new, best, ask, show, saved

    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Feed"
    static let caseDisplayRepresentations: [WidgetFeed: DisplayRepresentation] = [
        .top: "Top", .new: "New", .best: "Best", .ask: "Ask", .show: "Show", .saved: "Saved",
    ]

    var feed: Feed {
        switch self {
        case .top: .top
        case .new: .new
        case .best: .best
        case .ask: .ask
        case .show: .show
        case .saved: .saved
        }
    }
}
