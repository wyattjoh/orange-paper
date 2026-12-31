import SwiftUI
import WebKit

struct ArticleView: View {
    let title: String
    let url: URL
    let domain: String?
    let mode: ArticleMode

    var body: some View {
        Group {
            switch mode {
            case .reader: ReaderArticle(title: title, url: url)
            case .web: WebArticle(url: url)
            }
        }
        .appTitle(Text(domain ?? ""))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: url)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Link(destination: url) {
                    Label("Open in Safari", systemImage: "safari")
                }
            }
        }
    }
}

struct WebArticle: View {
    let url: URL

    @State private var page = WebPage(configuration: .insideSafeArea)
    @State private var hasFailed = false
    @State private var attempt = 0

    var body: some View {
        WebView(page)
            .webViewBackForwardNavigationGestures(.disabled)
            .opacity(hasFailed ? 0 : 1)
            .overlay(alignment: .top) {
                if page.isLoading {
                    ProgressView(value: page.estimatedProgress)
                        .progressViewStyle(.linear)
                        .transition(.opacity)
                }
            }
            .overlay {
                if hasFailed {
                    ContentUnavailableView {
                        Label("Can't open this page", systemImage: "wifi.exclamationmark")
                            .appFont(.title2, weight: .bold)
                    } actions: {
                        Button("Try Again") { attempt += 1 }
                            .appFont(.body)
                    }
                    .transition(.blurReplace)
                }
            }
            .animation(.smooth, value: page.isLoading)
            .animation(.smooth, value: hasFailed)
            .task(id: attempt) {
                hasFailed = false
                do {
                    for try await _ in page.load(url) {}
                } catch {
                    hasFailed = !Task.isCancelled
                }
            }
    }
}

extension WebPage.Configuration {
    /// The web view runs under the sidebar and the buttons, and WebKit normally lays pages out in
    /// the space between them. A page can opt out with `viewport-fit=cover`, so this takes it back.
    fileprivate static var insideSafeArea: Self {
        let script = """
            const contain = () => {
                for (const meta of document.querySelectorAll('meta[name="viewport" i]')) {
                    if (/viewport-fit\\s*=\\s*cover/i.test(meta.content)) {
                        meta.content = meta.content.replace(/viewport-fit\\s*=\\s*cover/i, 'viewport-fit=auto');
                    }
                }
            };
            contain();
            new MutationObserver(contain).observe(document, {
                childList: true, subtree: true, attributes: true, attributeFilter: ['content'],
            });
            """
        let configuration = Self()
        configuration.userContentController.addUserScript(
            WKUserScript(source: script, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        return configuration
    }
}
