import SwiftUI

/// The Open Font License has to travel with Paper Mono, so this shows the bundled copy in full.
struct FontLicenseView: View {
    private static let text = loadText()

    var body: some View {
        ScrollView {
            Text(Self.text)
                .appFont(.footnote)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
        }
        .appTitle(Text("Paper Mono"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private static func loadText() -> String {
        guard let url = Bundle.main.url(forResource: "PaperMono-OFL", withExtension: "txt"),
            let file = try? String(contentsOf: url, encoding: .utf8)
        else {
            assertionFailure("PaperMono-OFL.txt is missing from the app")
            return "https://openfontlicense.org"
        }
        return reflowed(file)
    }

    /// Joins the file's fixed-width lines so that paragraphs wrap to the screen. The wording stays as is.
    private static func reflowed(_ file: String) -> String {
        file.components(separatedBy: "\n\n")
            .map { paragraph in
                let lines = paragraph.split(separator: "\n")
                    .map { $0.trimmingCharacters(in: .whitespaces) }
                    .filter { !$0.allSatisfy { $0 == "-" } }
                guard let first = lines.first else { return "" }
                let isHeading = first.count < 40 && first == first.uppercased()
                return isHeading
                    ? ([first, lines.dropFirst().joined(separator: " ")]).joined(separator: "\n")
                    : lines.joined(separator: " ")
            }
            .filter { !$0.isEmpty }
            .joined(separator: "\n\n")
    }
}

#Preview {
    NavigationStack { FontLicenseView() }
        .preferredColorScheme(.dark)
}
