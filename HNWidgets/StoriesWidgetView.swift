import SwiftUI
import WidgetKit

struct StoriesWidgetView: View {
    let entry: StoriesEntry

    @Environment(\.widgetFamily) private var family

    var body: some View {
        if let lead = entry.lead {
            switch family {
            case .systemMedium: StoryListWidget(feed: entry.feed, stories: Array(entry.stories.prefix(3)))
            case .systemLarge: StoryListWidget(feed: entry.feed, stories: Array(entry.stories.prefix(6)))
            case .accessoryInline:
                Text(lead.story.title)
                    .widgetURL(StoryLink.url(for: lead.story.id))
            case .accessoryCircular: CommentCountWidget(story: lead.story)
            case .accessoryRectangular: LockScreenStoryWidget(story: lead.story)
            default: LeadStoryWidget(rank: lead.rank, story: lead.story)
            }
        } else {
            Text("No stories")
        }
    }
}

private struct LeadStoryWidget: View {
    let rank: Int
    let story: Story

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(rank, format: .number)
                .appFont(.title2, weight: .bold).monospacedDigit()
                .foregroundStyle(.tint)
                .contentTransition(.numericText(value: Double(rank)))
                .widgetAccentable()
            Text(story.title)
                .appFont(.headline, weight: .semibold)
                .minimumScaleFactor(0.8)
                .frame(maxHeight: .infinity, alignment: .topLeading)
                .id(story.id)
                .transition(.push(from: .bottom))
            StoryStats(commentCount: story.commentCount, points: story.points)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .widgetURL(StoryLink.url(for: story.id))
    }
}

private struct StoryListWidget: View {
    let feed: Feed
    let stories: [Story]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(stories.enumerated()), id: \.element.id) { index, story in
                Link(destination: StoryLink.url(for: story.id)) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(index + 1, format: .number)
                            .appFont(.subheadline).monospacedDigit()
                            .foregroundStyle(.tint)
                            .widgetAccentable()
                        Text(story.title)
                            .appFont(.subheadline, weight: .semibold)
                            .lineLimit(2)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Label(story.commentCount.formatted(), systemImage: "bubble.left")
                            .labelStyle(StatLabelStyle())
                            .appFont(.caption)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("\(story.commentCount) comments")
                    }
                    .frame(maxHeight: .infinity)
                }
            }
        }
        .accessibilityLabel(Text(feed.title))
    }
}

private struct LockScreenStoryWidget: View {
    let story: Story

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(story.title)
                .appFont(.headline, weight: .semibold)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
                .widgetAccentable()
            StoryStats(commentCount: story.commentCount, points: story.points)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .widgetURL(StoryLink.url(for: story.id))
    }
}

private struct CommentCountWidget: View {
    let story: Story

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 0) {
                Image(systemName: "bubble.left.fill")
                    .imageScale(.small)
                Text(story.commentCount, format: .number)
                    .appFont(.title3, weight: .bold).monospacedDigit()
                    .widgetAccentable()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(story.commentCount) comments on \(story.title)")
        .widgetURL(StoryLink.url(for: story.id))
    }
}

private struct StoryStats: View {
    let commentCount: Int
    let points: Int

    var body: some View {
        HStack(spacing: 10) {
            Label(commentCount.formatted(), systemImage: "bubble.left")
                .accessibilityLabel("\(commentCount) comments")
            Label(points.formatted(), systemImage: "arrow.up")
                .accessibilityLabel("\(points) points")
        }
        .labelStyle(StatLabelStyle())
        .appFont(.caption)
        .foregroundStyle(.secondary)
    }
}

private struct StatLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 3) {
            configuration.icon.imageScale(.small)
            configuration.title.monospacedDigit()
        }
    }
}

#Preview("Small", as: .systemSmall) {
    StoriesWidget()
} timeline: {
    StoriesEntry(date: .now, feed: .top, stories: SampleData.stories, leadIndex: 0)
    StoriesEntry(date: .now, feed: .top, stories: SampleData.stories, leadIndex: 1)
}

#Preview("Large", as: .systemLarge) {
    StoriesWidget()
} timeline: {
    StoriesEntry(date: .now, feed: .top, stories: SampleData.stories, leadIndex: 0)
}

#Preview("Lock Screen", as: .accessoryRectangular) {
    StoriesWidget()
} timeline: {
    StoriesEntry(date: .now, feed: .top, stories: SampleData.stories, leadIndex: 0)
}
