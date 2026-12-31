import Foundation

/// One visible line of a flattened comment tree.
struct CommentLine: Identifiable, Equatable {
    let id: Comment.ID
    let author: String
    let text: AttributedString
    let postedAt: Date
    /// The comments this one replies to, outermost first.
    let ancestors: [Comment.ID]
    let isAuthorOfStory: Bool
    let isCollapsed: Bool
    let hiddenReplies: Int
}

enum CommentThread {
    /// Depth-first lines, leaving out the replies under collapsed comments.
    static func lines(for comments: [Comment], by author: String, collapsed: Set<Comment.ID>) -> [CommentLine]
    {
        func flatten(_ comments: [Comment], ancestors: [Comment.ID]) -> [CommentLine] {
            comments.flatMap { comment in
                let isCollapsed = collapsed.contains(comment.id)
                let line = CommentLine(
                    id: comment.id,
                    author: comment.author,
                    text: comment.text,
                    postedAt: comment.postedAt,
                    ancestors: ancestors,
                    isAuthorOfStory: comment.author == author,
                    isCollapsed: isCollapsed,
                    hiddenReplies: isCollapsed ? comment.descendantCount : 0
                )
                return [line]
                    + (isCollapsed ? [] : flatten(comment.replies, ancestors: ancestors + [comment.id]))
            }
        }
        return flatten(comments, ancestors: [])
    }

    /// The first top-level comment after the one at the top of the screen.
    static func nextThread(after current: Comment.ID?, in lines: [CommentLine]) -> Comment.ID? {
        let start = lines.firstIndex { $0.id == current }.map { $0 + 1 } ?? 0
        return lines[start...].first { $0.ancestors.isEmpty }?.id
    }
}
