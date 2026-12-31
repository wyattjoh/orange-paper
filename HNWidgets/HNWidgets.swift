import SwiftUI
import WidgetKit

@main
struct HNWidgets: WidgetBundle {
    var body: some Widget {
        StoriesWidget()
    }
}

/// Small doubles as the StandBy widget. The accessory sizes are for the Lock Screen.
struct StoriesWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "stories", intent: SelectFeedIntent.self, provider: StoriesProvider()) {
            entry in
            StoriesWidgetView(entry: entry)
                .tint(entry.tint.color)
                .environment(\.appFont, entry.font)
                .containerBackground(.background, for: .widget)
        }
        .configurationDisplayName("Stories")
        .description("The latest from a Hacker News feed.")
        .supportedFamilies([
            .systemSmall, .systemMedium, .systemLarge, .accessoryInline, .accessoryCircular,
            .accessoryRectangular,
        ])
    }
}
