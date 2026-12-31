import SwiftUI

/// The pane behind a story's title, which scrolls away with it.
struct HeaderGlass: View {
    /// Far enough past the title to reach under the bars, and to stay covered when pulled down.
    /// The scroll view clips the rest.
    private static let bleed = 1000.0
    /// Just past the bars beside the comments, so that the rim's light stays in view.
    private static let edgeBleed = 120.0

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let isDark = colorScheme == .dark

        ZStack(alignment: .bottom) {
            // Glass only looks like glass with light to bend, and the paper has none.
            GlassGlow(alignment: .topTrailing, offset: CGSize(width: 60, height: -90))
                .opacity(isDark ? 0.26 : 0.24)
                .clipShape(BleedingRectangle(bleed: Self.bleed))
            // The system's own rim is brighter than ours, so it spills past the bottom to be cut off.
            Color.clear
                .overlay {
                    Color.clear
                        .glassEffect(.clear, in: .rect)
                        .padding(-Self.bleed)
                }
                .clipShape(BleedingRectangle(bleed: Self.bleed))
                .opacity(isDark ? 0.45 : 0.6)
            GlassEdge(edge: .bottom)
                .padding(.horizontal, -Self.edgeBleed)
        }
        .background(alignment: .bottom) {
            // The shadow the pane casts on the comments below.
            LinearGradient(
                colors: [.black.opacity(isDark ? 0.2 : 0.04), .clear],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: 16)
            .padding(.horizontal, -Self.bleed)
            .offset(y: 16)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// The quieter pane behind the story list when it sits beside the comments.
struct PanelGlass: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let isDark = colorScheme == .dark

        ZStack(alignment: .trailing) {
            GlassGlow(alignment: .bottomLeading, offset: CGSize(width: -120, height: 60))
                .opacity(isDark ? 0.16 : 0.18)
            Rectangle()
                .fill(isDark ? .white.opacity(0.035) : .black.opacity(0.035))
            GlassEdge(edge: .trailing)
        }
        .clipped()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct GlassGlow: View {
    let alignment: Alignment
    let offset: CGSize

    var body: some View {
        // An overlay, so that the light never makes a short pane taller.
        Color.clear.overlay(alignment: alignment) {
            Ellipse()
                .fill(.tint)
                .frame(width: 340, height: 170)
                .blur(radius: 60)
                .offset(offset)
        }
    }
}

/// The rounded edge of a pane, which gently bends the paper behind it.
private struct GlassEdge: View {
    let edge: Edge

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.hasPaperGrain) private var hasPaperGrain

    /// How much each strip magnifies the paper. The bend steepens toward the rim.
    private static let magnifications = [1.3, 1.7, 2.3, 3.2, 4.5]

    var body: some View {
        let isDark = colorScheme == .dark
        let isHorizontal = edge == .top || edge == .bottom
        let stack =
            isHorizontal ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))

        stack {
            stack {
                ForEach(Self.magnifications, id: \.self) { magnification in
                    Color.white.opacity(isDark ? 0.006 : 0.075)
                        .overlay {
                            if hasPaperGrain, let grain = PaperGrain.tile(magnifiedBy: magnification) {
                                grain
                                    .resizable(resizingMode: .tile)
                                    .foregroundStyle(isDark ? .white : .black)
                                    .opacity(isDark ? 0.035 : 0.025)
                            }
                        }
                        .frame(width: isHorizontal ? nil : 3, height: isHorizontal ? 3 : nil)
                        .clipped()
                }
            }
            .mask {
                LinearGradient(
                    colors: [.clear, .black],
                    startPoint: isHorizontal ? .top : .leading, endPoint: isHorizontal ? .bottom : .trailing)
            }
            // Like the system's glass buttons, the rim catches light at its ends and fades between,
            // at about half their strength.
            LinearGradient(
                colors: [0.5, 0.1, 0.05, 0.3].map { .white.opacity($0 * (isDark ? 0.11 : 0.4)) },
                startPoint: isHorizontal ? .leading : .top, endPoint: isHorizontal ? .trailing : .bottom
            )
            .frame(width: isHorizontal ? nil : 0.5, height: isHorizontal ? 0.5 : nil)
        }
    }
}

private nonisolated struct BleedingRectangle: Shape {
    let bleed: Double

    /// Spills past every side but the bottom.
    func path(in rect: CGRect) -> Path {
        Path(
            CGRect(
                x: rect.minX - bleed, y: rect.minY - bleed, width: rect.width + 2 * bleed,
                height: rect.height + bleed))
    }
}
