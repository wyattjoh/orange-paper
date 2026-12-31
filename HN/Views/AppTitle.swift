import SwiftUI

extension View {
    /// A navigation title in the reader's chosen font. Use this in place of `navigationTitle(_:)`.
    func appTitle(_ title: Text) -> some View {
        navigationTitle(title)
            .background { TitleFontSetter().accessibilityHidden(true) }
    }
}

/// Restyles the system's own titles. SwiftUI can only swap in a custom title view, which gives up
/// the large title and its placement.
private struct TitleFontSetter: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> TitleFontController {
        TitleFontController()
    }

    func updateUIViewController(_ controller: TitleFontController, context: Context) {
        // Reading the text size updates the titles when it changes.
        _ = context.environment.dynamicTypeSize
        controller.appFont = context.environment.appFont
    }
}

private final class TitleFontController: UIViewController {
    var appFont = AppFont.sans {
        didSet { apply() }
    }

    override func didMove(toParent parent: UIViewController?) {
        super.didMove(toParent: parent)
        apply()
    }

    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        apply()
    }

    private func apply() {
        // The proxy covers bars made later, such as when unfolding splits the stack in two.
        // It leaves bars already on screen alone, so this page's bar is set as well.
        for bar in [UINavigationBar.appearance(), navigationController?.navigationBar].compactMap(\.self) {
            bar.titleTextAttributes = [.font: appFont.uiFont(.headline, weight: .semibold)]
            bar.largeTitleTextAttributes = [.font: appFont.uiFont(.largeTitle, weight: .bold)]
        }
    }
}
