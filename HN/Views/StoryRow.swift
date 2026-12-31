import SwiftUI

struct StoryRow: View {
    let rank: Int
    let kind: StoryKind?
    let title: String
    let domain: String?
    let points: Int
    let commentCount: Int
    let postedAt: Date
    let isDimmed: Bool
    let isBookmarked: Bool

    @ScaledMetric(relativeTo: .headline) private var rankWidth = 16.0

    var body: some View {
        HStack(alignment: .titleBaseline, spacing: 8) {
            Text(rank, format: .number)
                .appFont(.subheadline).monospacedDigit()
                .contentTransition(.numericText(value: Double(rank)))
                .foregroundStyle(.tint)
                .frame(minWidth: rankWidth, alignment: .trailing)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                if let kind {
                    StoryKindLabel(kind: kind)
                }
                Text(title)
                    .appFont(.headline, weight: .semibold)
                    .foregroundStyle(isDimmed ? .secondary : .primary)
                    .alignmentGuide(.titleBaseline) { $0[.firstTextBaseline] }
                HStack(spacing: 12) {
                    Label(commentCount.formatted(), systemImage: "bubble.left")
                        .appFont(.footnote, weight: .semibold)
                        .accessibilityLabel("\(commentCount) comments")
                    Label(points.formatted(), systemImage: "arrow.up")
                        .accessibilityLabel("\(points) points")
                    Text(postedAt.shortAge)
                    if isBookmarked {
                        Image(systemName: "bookmark.fill")
                            .imageScale(.small)
                            .foregroundStyle(.tint)
                            .accessibilityLabel("Saved")
                            .transition(.scale.combined(with: .opacity))
                    }
                    if let domain {
                        Text(domain)
                            .truncationMode(.middle)
                    }
                }
                .labelStyle(CompactLabelStyle())
                .appFont(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }
        }
        .padding(.vertical, 4)
        .animation(.snappy, value: isBookmarked)
        .animation(.smooth, value: isDimmed)
    }
}

extension VerticalAlignment {
    private nonisolated enum TitleBaseline: AlignmentID {
        static func defaultValue(in context: ViewDimensions) -> CGFloat {
            context[.firstTextBaseline]
        }
    }

    /// Lines the rank up with the title's first line, even when a label sits above it.
    fileprivate static let titleBaseline = VerticalAlignment(TitleBaseline.self)
}

struct CompactLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 3) {
            configuration.icon.imageScale(.small)
            configuration.title.monospacedDigit()
        }
    }
}
