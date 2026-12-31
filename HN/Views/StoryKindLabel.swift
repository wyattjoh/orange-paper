import SwiftUI

/// Sits above a title to tell Ask HN, Show HN and similar posts from ordinary links.
struct StoryKindLabel: View {
    let kind: StoryKind

    var body: some View {
        Text(verbatim: kind.rawValue)
            .appFont(.caption, weight: .bold)
            .foregroundStyle(.tint)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(.tint.opacity(0.16), in: .capsule)
    }
}

#Preview {
    VStack {
        ForEach(StoryKind.allCases, id: \.self) { StoryKindLabel(kind: $0) }
    }
    .preferredColorScheme(.dark)
}
