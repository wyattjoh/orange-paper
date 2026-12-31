import SwiftUI

/// Docks the sidebar on a swipe from the left edge, the way the toolbar button does.
///
/// The system's own swipe floats the sidebar over the page even when there's room beside it, and
/// then forces it open again on the next push. Turning off `presentsWithGesture` doesn't stop it,
/// and hides the toolbar button too, so this adds a swipe to the split view controller that goes
/// first. Place it inside the detail column.
struct SidebarSwipe: UIViewControllerRepresentable {
    let isEnabled: Bool
    let onSwipe: () -> Void

    func makeUIViewController(context: Context) -> Controller { Controller() }

    func updateUIViewController(_ controller: Controller, context: Context) {
        controller.isEnabled = isEnabled
        controller.onSwipe = onSwipe
        controller.apply()
    }

    static func dismantleUIViewController(_ controller: Controller, coordinator: ()) {
        controller.detach()
    }

    final class Controller: UIViewController, UIGestureRecognizerDelegate {
        var isEnabled = false
        var onSwipe: () -> Void = {}

        private weak var split: UISplitViewController?
        private lazy var edgePan: UIScreenEdgePanGestureRecognizer = {
            let pan = UIScreenEdgePanGestureRecognizer(target: self, action: #selector(panned))
            pan.edges = .left
            pan.delegate = self
            return pan
        }()

        override func viewDidLoad() {
            super.viewDidLoad()
            view.isUserInteractionEnabled = false
        }

        override func viewIsAppearing(_ animated: Bool) {
            super.viewIsAppearing(animated)
            apply()
        }

        func apply() {
            guard let split = splitViewController else { return }
            if self.split !== split {
                detach()
                self.split = split
                split.view.addGestureRecognizer(edgePan)
            }
            edgePan.isEnabled = isEnabled
        }

        func detach() {
            split?.view.removeGestureRecognizer(edgePan)
            split = nil
        }

        /// Touches away from the edge fail this swipe at once, so others aren't held up.
        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            otherGestureRecognizer is UIPanGestureRecognizer
        }

        @objc private func panned() {
            if edgePan.state == .began { onSwipe() }
        }
    }
}
