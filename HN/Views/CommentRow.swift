import SwiftUI

/// Tapping the comment toggles it. Tapping a thread line closes the ancestor that line belongs to.
struct CommentRow: View {
    let line: CommentLine
    let hasDivider: Bool
    let onToggle: (Comment.ID) -> Void
    let onBlock: (String) -> Void

    /// Deeper replies share the last indent so text keeps a readable width.
    private static let maxIndent = 6

    var body: some View {
        VStack(spacing: 0) {
            if hasDivider {
                Divider()
            }
            HStack(alignment: .top, spacing: 0) {
                ForEach(line.ancestors.prefix(Self.maxIndent), id: \.self) { ancestor in
                    ThreadLine { onToggle(ancestor) }
                }
                CommentBody(line: line)
                    .padding(.vertical, 10)
                    .contentShape(.rect)
                    .onTapGesture { onToggle(line.id) }
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityValue(line.isCollapsed ? Text("Collapsed") : Text("Expanded"))
                    .contextMenu {
                        if let root = line.ancestors.first {
                            Button("Collapse thread", systemImage: "rectangle.compress.vertical") {
                                onToggle(root)
                            }
                        }
                        Button("Copy", systemImage: "doc.on.doc") {
                            UIPasteboard.general.string = String(line.text.characters)
                        }
                        if !line.author.isEmpty, line.author != Comment.deleted {
                            Divider()
                            ModerationButtons(
                                report: PostReport(id: line.id, author: line.author), onBlock: onBlock)
                        }
                    }
            }
            .padding(.horizontal)
        }
    }
}

private struct ThreadLine: View {
    let action: () -> Void

    var body: some View {
        Rectangle()
            .fill(.tertiary)
            .frame(width: 2)
            .padding(.trailing, 14)
            .contentShape(.rect)
            .onTapGesture(perform: action)
            .accessibilityHidden(true)
    }
}

private struct CommentBody: View {
    let line: CommentLine

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(line.author)
                    .appFont(.footnote, weight: .semibold)
                    .foregroundStyle(line.isAuthorOfStory ? AnyShapeStyle(.tint) : AnyShapeStyle(.primary))
                if line.isAuthorOfStory {
                    Text("OP")
                        .appFont(.caption2, weight: .bold)
                        .foregroundStyle(.tint)
                }
                Text(line.postedAt.shortAge)
                    .foregroundStyle(.secondary)
                Spacer(minLength: 0)
                if line.hiddenReplies > 0 {
                    Text("+\(line.hiddenReplies)")
                        .monospacedDigit()
                        .foregroundStyle(.tint)
                        .transition(.scale.combined(with: .opacity))
                        .accessibilityLabel("\(line.hiddenReplies) hidden replies")
                }
                Image(systemName: "chevron.down")
                    .imageScale(.small)
                    .foregroundStyle(.tertiary)
                    .rotationEffect(.degrees(line.isCollapsed ? -90 : 0))
                    .accessibilityHidden(true)
            }
            .appFont(.footnote)
            .lineLimit(1)
            Text(line.text)
                .appFont(line.isCollapsed ? .footnote : .callout)
                .foregroundStyle(line.isCollapsed ? .secondary : .primary)
                .lineSpacing(2)
                .lineLimit(line.isCollapsed ? 1 : nil)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
