import Foundation
import WebKit

struct ArticleBlock: Identifiable {
    enum Kind: String {
        case heading, paragraph, item, quote, code
    }

    let id: Int
    let kind: Kind
    let text: String
}

enum ArticleExtractor {
    /// Below this many characters it's a caption or a cookie notice, not an article.
    private static let minimumLength = 400

    /// The article's text, or nothing when the page doesn't load or has no article in it.
    static func blocks(at url: URL) async -> [ArticleBlock] {
        let page = WebPage()
        do {
            for try await _ in page.load(url) {}
            let result = try await page.callJavaScript(script)
            let blocks = (result as? [[String: String]] ?? []).enumerated().compactMap { index, block in
                block["kind"].flatMap(ArticleBlock.Kind.init).map {
                    ArticleBlock(id: index, kind: $0, text: block["text"] ?? "")
                }
            }
            return blocks.reduce(0) { $0 + $1.text.count } < minimumLength ? [] : blocks
        } catch {
            return []
        }
    }

    /// Picks the element holding the most paragraph text, crediting each paragraph to its parent
    /// and half to its grandparent, then lists its readable parts in order.
    private static let script = """
        const skipped = 'nav, footer, aside, header, form, [role="navigation"], [aria-hidden="true"]';
        const scores = new Map();
        const credit = (element, points) => {
            if (element) scores.set(element, (scores.get(element) || 0) + points);
        };
        for (const p of document.querySelectorAll('p')) {
            const length = p.innerText.trim().length;
            if (length < 25 || p.closest(skipped)) continue;
            credit(p.parentElement, length);
            credit(p.parentElement?.parentElement, length / 2);
        }
        const best = [...scores].sort((a, b) => b[1] - a[1])[0]?.[0];
        if (!best) return [];
        const root = best.closest('article') || best;
        const kinds = {
            H1: 'heading', H2: 'heading', H3: 'heading', H4: 'heading',
            P: 'paragraph', LI: 'item', BLOCKQUOTE: 'quote', PRE: 'code',
        };
        const selector = Object.keys(kinds).join(',').toLowerCase();
        const blocks = [];
        for (const element of root.querySelectorAll(selector)) {
            if (element.closest('nav, footer, aside, form') || element.parentElement.closest('li, blockquote, pre')) continue;
            const text = element.innerText.trim();
            if (text && !(element.tagName === 'H1' && !blocks.length)) {
                blocks.push({ kind: kinds[element.tagName], text });
            }
        }
        return blocks;
        """
}
