import SwiftUI

struct LoadFailure: View {
    let title: LocalizedStringKey
    let retry: () async -> Void

    var body: some View {
        ContentUnavailableView {
            Label(title, systemImage: "wifi.exclamationmark")
                .appFont(.title2, weight: .bold)
        } actions: {
            Button("Try Again") { Task { await retry() } }
                .appFont(.body)
        }
    }
}
