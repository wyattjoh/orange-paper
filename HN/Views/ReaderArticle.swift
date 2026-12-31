import SwiftUI
import WebKit

/// Loads the page out of sight, then shows its text in the reader's own font.
struct ReaderArticle: View {
    let title: String
    let url: URL

    @State private var phase = Phase.loading

    private enum Phase {
        case loading
        case loaded([ArticleBlock])
        /// Nothing readable, such as a video or an app, so the page itself is shown.
        case unreadable
    }

    var body: some View {
        ZStack {
            switch phase {
            case .loading:
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .transition(.opacity)
            case .loaded(let blocks):
                ArticleText(title: title, blocks: blocks)
                    .transition(.opacity)
            case .unreadable:
                WebArticle(url: url)
                    .transition(.opacity)
            }
        }
        .paperBackground()
        .task(id: url) {
            let blocks = await ArticleExtractor.blocks(at: url)
            guard !Task.isCancelled else { return }
            withAnimation(.smooth) { phase = blocks.isEmpty ? .unreadable : .loaded(blocks) }
        }
    }
}

private struct ArticleText: View {
    let title: String
    let blocks: [ArticleBlock]

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 18) {
                Text(title)
                    .appFont(.largeTitle, weight: .bold)
                    .accessibilityAddTraits(.isHeader)
                ForEach(blocks) { ArticleBlockView(kind: $0.kind, text: $0.text) }
            }
            .appFont(.body)
            .textSelection(.enabled)
            .frame(maxWidth: 640, alignment: .leading)
            .padding()
            .frame(maxWidth: .infinity)
        }
    }
}

private struct ArticleBlockView: View {
    let kind: ArticleBlock.Kind
    let text: String

    var body: some View {
        switch kind {
        case .heading:
            Text(text)
                .appFont(.title3, weight: .bold)
                .accessibilityAddTraits(.isHeader)
        case .paragraph:
            Text(text)
                .lineSpacing(5)
        case .item:
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(verbatim: "•").foregroundStyle(.tint)
                Text(text).lineSpacing(5)
            }
        case .quote:
            Text(text)
                .lineSpacing(5)
                .foregroundStyle(.secondary)
                .padding(.leading, 14)
                .overlay(alignment: .leading) {
                    Rectangle().fill(.tint).frame(width: 2)
                }
        case .code:
            ScrollView(.horizontal) {
                Text(text)
                    .font(AppFont.mono.font(.footnote, weight: .regular))
                    .padding(12)
            }
            .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: 10))
        }
    }
}
