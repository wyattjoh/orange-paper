import SwiftUI

/// What a long press on a story shows: the top of its discussion.
struct StoryPreview: View {
    let kind: StoryKind?
    let title: String
    let domain: String?
    /// How many comments to leave room for while they load.
    let commentCount: Int
    let load: () async -> [Comment]

    @State private var comments: [Comment] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if kind != nil || domain != nil {
                HStack(spacing: 8) {
                    if let kind {
                        StoryKindLabel(kind: kind)
                    }
                    if let domain {
                        Text(domain)
                            .appFont(.subheadline)
                            .foregroundStyle(.tint)
                    }
                }
            }
            Text(title)
                .appFont(.title3, weight: .bold)
            ForEach(0..<commentCount, id: \.self) { index in
                let comment = comments.indices.contains(index) ? comments[index] : nil
                Divider()
                VStack(alignment: .leading, spacing: 4) {
                    Text(comment?.author ?? "someone")
                        .appFont(.footnote, weight: .semibold)
                    Text(comment?.text ?? AttributedString(String(repeating: "Loading ", count: 14)))
                        .appFont(.callout)
                        .foregroundStyle(.secondary)
                        // The preview can't grow once it's up.
                        .lineLimit(3, reservesSpace: true)
                }
                .redacted(reason: comment == nil ? .placeholder : [])
            }
        }
        .padding()
        .frame(width: 340, alignment: .leading)
        .task {
            let loaded = await load()
            withAnimation(.smooth) { comments = loaded }
        }
    }
}
