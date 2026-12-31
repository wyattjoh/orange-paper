import Foundation

/// Invented stories, people and comments for the design prototype.
nonisolated enum SampleData {
    static let stories = posts.map(\.story)

    /// Every top-level comment, by ID.
    static let threads = Dictionary(uniqueKeysWithValues: posts.flatMap(\.comments).map { ($0.id, $0) })

    private static let posts: [Post] = [
        post(
            1, "We replaced our message queue with a single SQLite file",
            "https://blog.example.com/sqlite-queue", "marlowe_k", 842, 190, threads: [0, 1, 2, 3, 4]),
        post(
            2, "Show HN: A mechanical calculator simulator, accurate to the gear",
            "https://gears.example.org", "ottilie", 611, 260, threads: [3, 0, 5]),
        post(
            3, "The quiet return of the RSS reader", "https://www.example.net/rss", "fenwick", 498, 330,
            threads: [5, 2, 1, 4]),
        post(
            4, "Reverse engineering a 1987 synthesizer's custom chip", "https://chips.example.org/synth",
            "dieshot", 377, 410, threads: [2, 4]),
        post(
            5, "Ask HN: What small tool do you use every single day?", nil, "tamsin_r", 524, 480,
            text:
                "Not the big ones. I mean the forty-line script or odd little utility you'd miss within an hour if it vanished.",
            threads: [4, 5, 0, 2, 3, 1]),
        post(
            6, "Why your garbage collector pauses at exactly the wrong moment",
            "https://runtime.example.dev/gc-pauses", "heapwalker", 289, 95, threads: [1, 3]),
        post(
            7, "A field guide to the world's remaining paper map makers", "https://maps.example.com/makers",
            "contourline", 233, 620, threads: [5]),
        post(
            8, "Fitting a chess engine into a QR code", "https://tiny.example.org/chess", "bytegolfer", 706,
            700, threads: [0, 4, 3]),
        post(
            9, "Notes on running a home server for ten years", "https://homelab.example.net/ten-years",
            "rackmount", 455, 150, threads: [2, 1, 0]),
        post(
            10, "Show HN: I built a tide clock that needs no internet connection",
            "https://tides.example.com", "estuary", 198, 45, threads: [3, 5]),
        post(
            11, "The surprisingly deep history of the ampersand", "https://type.example.org/ampersand",
            "serifsam", 167, 840, threads: [4]),
        post(
            12, "Ask HN: How do you read long technical papers without losing the thread?", nil, "quillon",
            141, 25,
            text:
                "I get to page six and realise I've absorbed nothing since page two. What actually works for you?",
            threads: [1, 5]),
        post(
            13, "Postmortem: the day every certificate expired at once",
            "https://status.example.dev/postmortem", "oncall_ivy", 934, 1100, threads: [0, 2, 3, 1]),
        post(
            14, "Learning to solder in your fifties", "https://bench.example.net/solder", "fluxcapable", 312,
            560, threads: [5, 4]),
    ]

    private struct Post {
        let story: Story
        let comments: [Comment]
    }

    private static func post(
        _ id: Int, _ title: String, _ url: String?, _ author: String, _ points: Int, _ minutesAgo: Int,
        text: String? = nil, threads indices: [Int]
    ) -> Post {
        var nextID = id * 1000
        func build(_ draft: Draft, postedMinutesAgo: Int) -> Comment {
            nextID += 1
            let commentID = nextID
            let replyAge = max(postedMinutesAgo * 3 / 4, 1)
            return Comment(
                id: commentID,
                author: draft.author ?? author,
                text: AttributedString(draft.text),
                postedAt: .now.addingTimeInterval(-Double(postedMinutesAgo) * 60),
                replies: draft.replies.map { build($0, postedMinutesAgo: replyAge) }
            )
        }
        let comments = indices.map { build(drafts[$0], postedMinutesAgo: minutesAgo * 4 / 5) }
        let story = Story(
            id: id,
            title: title,
            url: url.flatMap(URL.init(string:)),
            text: text.map { AttributedString($0) },
            author: author,
            points: points,
            postedAt: .now.addingTimeInterval(-Double(minutesAgo) * 60),
            commentCount: comments.reduce(0) { $0 + 1 + $1.descendantCount },
            threadIDs: comments.map(\.id)
        )
        return Post(story: story, comments: comments)
    }

    private struct Draft {
        /// Nil means the person who posted the story.
        let author: String?
        let text: String
        var replies: [Draft] = []
    }

    private static let drafts: [Draft] = [
        Draft(
            author: "pellucid",
            text:
                "The part that gets skipped in write-ups like this is how much simpler the failure modes become. You go from \"which of the five moving pieces is lying to me\" to \"is the file there and is it valid\".",
            replies: [
                Draft(
                    author: "north_ferry",
                    text: "Agreed, but you're trading that for a single machine. Fine until it isn't.",
                    replies: [
                        Draft(
                            author: nil,
                            text:
                                "We did the maths on that. Restoring from the replica takes under a minute, and we've needed it once in three years. The old setup paged us monthly.",
                            replies: [
                                Draft(
                                    author: "north_ferry",
                                    text:
                                        "That's a much better answer than I expected. Would love to see that number in the post itself."
                                ),
                                Draft(
                                    author: "kestrel9",
                                    text:
                                        "Once in three years is also about how often I remember to test my backups."
                                ),
                            ])
                    ]),
                Draft(
                    author: "sablewood", text: "\"Is the file there and is it valid\" should be on a poster."),
            ]),
        Draft(
            author: "greywacke",
            text:
                "I tried something similar in 2019 and backed out after two months. The thing that got us was a batch job nobody remembered, holding a lock for eleven minutes every night.\n\nIf you go this way, log every lock held longer than a second from day one.",
            replies: [
                Draft(author: "ambrose_t", text: "The batch job nobody remembers is a universal constant.")
            ]),
        Draft(
            author: "liminal_ox",
            text: "Lovely writing. More engineering posts should admit which parts were luck.",
            replies: [
                Draft(
                    author: nil,
                    text:
                        "Thank you! There was an entire section on luck that got cut for length. Maybe it deserves its own post.",
                    replies: [
                        Draft(author: "liminal_ox", text: "Please do. I'd read that one first.")
                    ])
            ]),
        Draft(
            author: "wren_and_co",
            text:
                "Counterpoint: this works because the team is four people who all sit in the same room. I've seen the same idea fall apart at forty, and it wasn't for technical reasons.",
            replies: [
                Draft(
                    author: "pellucid",
                    text: "Most teams are four people, though. We write advice as if everyone is at forty."),
                Draft(
                    author: "holloway", text: "What did it fall apart over, if you can say?",
                    replies: [
                        Draft(
                            author: "wren_and_co",
                            text: "Ownership. Everybody could change it, so nobody was looking after it.",
                            replies: [
                                Draft(author: "holloway", text: "Ah. That one.")
                            ])
                    ]),
            ]),
        Draft(author: "juniper_vale", text: "Is the source available anywhere? I couldn't find a link."),
        Draft(
            author: "old_harbour",
            text:
                "I've been doing this by hand for twenty years and it is oddly moving to see somebody young take it seriously.",
            replies: [
                Draft(
                    author: "tamarack", text: "Twenty years by hand! Do you have photos or notes online?",
                    replies: [
                        Draft(
                            author: "old_harbour",
                            text:
                                "Three shoeboxes of index cards. My daughter keeps threatening to scan them.")
                    ])
            ]),
    ]
}
