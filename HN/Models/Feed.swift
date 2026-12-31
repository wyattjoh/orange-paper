import SwiftUI

nonisolated enum Feed: String, CaseIterable, Identifiable {
    case top, new, best, ask, show, saved

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .top: "Top"
        case .new: "New"
        case .best: "Best"
        case .ask: "Ask"
        case .show: "Show"
        case .saved: "Saved"
        }
    }

    var symbol: String {
        switch self {
        case .top: "flame"
        case .new: "clock"
        case .best: "trophy"
        case .ask: "questionmark.bubble"
        case .show: "sparkles"
        case .saved: "bookmark"
        }
    }
}
