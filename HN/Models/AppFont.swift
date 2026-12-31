import SwiftUI

enum AppFont: String, CaseIterable, Identifiable {
    case sans, serif, mono

    static let key = "font"

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .sans: "Sans"
        case .serif: "Serif"
        case .mono: "Paper Mono"
        }
    }

    func font(_ style: Font.TextStyle, weight: Font.Weight) -> Font {
        switch self {
        case .sans: .system(style, weight: weight)
        case .serif: .system(style, design: .serif, weight: weight)
        case .mono: .custom(Self.monoFace(weight), size: Self.monoSize(style), relativeTo: style)
        }
    }

    /// The same font for UIKit, which draws the navigation titles.
    func uiFont(_ style: UIFont.TextStyle, weight: UIFont.Weight) -> UIFont {
        let size = UIFontDescriptor.preferredFontDescriptor(
            withTextStyle: style, compatibleWith: UITraitCollection(preferredContentSizeCategory: .large)
        ).pointSize
        let system = UIFont.systemFont(ofSize: size, weight: weight)
        let font: UIFont? =
            switch self {
            case .sans: system
            case .serif: system.fontDescriptor.withDesign(.serif).map { UIFont(descriptor: $0, size: size) }
            case .mono:
                UIFont(
                    name: Self.monoFace(weight == .bold ? .bold : .semibold), size: size * Self.monoScale)
            }
        return UIFontMetrics(forTextStyle: style).scaledFont(for: font ?? system)
    }

    private static func monoFace(_ weight: Font.Weight) -> String {
        switch weight {
        case .bold: "PaperMono-Bold"
        case .semibold: "PaperMono-SemiBold"
        default: "PaperMono-Regular"
        }
    }

    /// Takes sizes down a little because monospaced letters run wide.
    private static let monoScale = 0.92

    /// The system's default sizes, scaled.
    private static func monoSize(_ style: Font.TextStyle) -> CGFloat {
        let size: CGFloat =
            switch style {
            case .largeTitle: 34
            case .title: 28
            case .title2: 22
            case .title3: 20
            case .callout: 16
            case .subheadline: 15
            case .footnote: 13
            case .caption: 12
            case .caption2: 11
            default: 17
            }
        return size * monoScale
    }
}

extension EnvironmentValues {
    @Entry var appFont = AppFont.sans
}

extension View {
    /// Text in the reader's chosen font. Use this in place of `font(_:)`.
    func appFont(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> some View {
        modifier(AppFontModifier(style: style, weight: weight))
    }
}

private struct AppFontModifier: ViewModifier {
    let style: Font.TextStyle
    let weight: Font.Weight

    @Environment(\.appFont) private var appFont

    func body(content: Content) -> some View {
        content.font(appFont.font(style, weight: weight))
    }
}
