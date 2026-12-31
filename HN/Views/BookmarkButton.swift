import SwiftUI

struct BookmarkButton: View {
    let isBookmarked: Bool
    let action: () -> Void

    var body: some View {
        Button(
            isBookmarked ? "Remove bookmark" : "Bookmark",
            systemImage: isBookmarked ? "bookmark.fill" : "bookmark",
            action: action
        )
        .contentTransition(.symbolEffect(.replace))
        .sensoryFeedback(.success, trigger: isBookmarked) { _, isBookmarked in isBookmarked }
    }
}
