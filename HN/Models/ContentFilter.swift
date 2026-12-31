import Foundation

/// The people and words a reader has chosen not to see.
nonisolated struct ContentFilter: Codable, Equatable, Sendable {
    private(set) var blockedAuthors: [String] = []
    private(set) var mutedWords: [String] = []

    static let key = "contentFilter"

    var isEmpty: Bool { blockedAuthors.isEmpty && mutedWords.isEmpty }

    mutating func block(_ author: String) {
        guard !author.isEmpty, !blockedAuthors.contains(author) else { return }
        blockedAuthors.append(author)
        blockedAuthors.sort { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    mutating func unblock(_ author: String) {
        blockedAuthors.removeAll { $0 == author }
    }

    mutating func mute(_ word: String) {
        let word = word.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !word.isEmpty, !mutedWords.contains(word) else { return }
        mutedWords.append(word)
        mutedWords.sort { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    mutating func unmute(_ word: String) {
        mutedWords.removeAll { $0 == word }
    }

    func isBlocked(_ author: String) -> Bool {
        blockedAuthors.contains(author)
    }

    func allows(_ story: Story) -> Bool {
        !isBlocked(story.author) && !mentionsMutedWord(story.title)
            && !(story.text.map { mentionsMutedWord($0) } ?? false)
    }

    /// Leaves out hidden comments along with everything said in reply to them.
    func visible(_ comments: [Comment]) -> [Comment] {
        guard !isEmpty else { return comments }
        return comments.compactMap { comment in
            guard !isBlocked(comment.author), !mentionsMutedWord(comment.text) else { return nil }
            return Comment(
                id: comment.id, author: comment.author, text: comment.text, postedAt: comment.postedAt,
                replies: visible(comment.replies))
        }
    }

    private func mentionsMutedWord(_ text: AttributedString) -> Bool {
        !mutedWords.isEmpty && mentionsMutedWord(String(text.characters))
    }

    private func mentionsMutedWord(_ text: String) -> Bool {
        mutedWords.contains { Self.contains($0, in: text) }
    }

    /// Matches whole words only, so muting "ai" leaves "said" alone.
    private static func contains(_ word: String, in text: String) -> Bool {
        var start = text.startIndex
        while let match = text.range(
            of: word, options: [.caseInsensitive, .diacriticInsensitive], range: start..<text.endIndex)
        {
            let continuesBefore = text[..<match.lowerBound].last.map(isWordCharacter) ?? false
            let continuesAfter = text[match.upperBound...].first.map(isWordCharacter) ?? false
            if !continuesBefore, !continuesAfter { return true }
            start = match.upperBound
        }
        return false
    }

    private static func isWordCharacter(_ character: Character) -> Bool {
        character.isLetter || character.isNumber
    }
}
