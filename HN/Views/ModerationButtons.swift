import SwiftUI

/// Menu items for a post the reader objects to.
struct ModerationButtons: View {
    let report: PostReport
    let onBlock: (String) -> Void

    @Environment(\.openURL) private var openURL

    var body: some View {
        Button("Report", systemImage: "flag") {
            openURL(report.email) { isAccepted in
                // Without a mail app, the post's own page is the other place to flag it.
                if !isAccepted { openURL(report.page) }
            }
        }
        Button("Block \(report.author)", systemImage: "person.slash", role: .destructive) {
            onBlock(report.author)
        }
    }
}

extension View {
    /// Asks before blocking `author`, and clears it afterwards.
    func blockAlert(for author: Binding<String?>, block: @escaping (String) -> Void) -> some View {
        alert(
            "Block this person?",
            isPresented: Binding {
                author.wrappedValue != nil
            } set: { isPresented in
                if !isPresented { author.wrappedValue = nil }
            },
            presenting: author.wrappedValue
        ) { author in
            Button("Block", role: .destructive) { block(author) }
            Button("Cancel", role: .cancel) {}
        } message: { author in
            Text(
                "You won't see stories or comments from \(author), or replies to them. You can undo this in Settings."
            )
        }
    }
}
