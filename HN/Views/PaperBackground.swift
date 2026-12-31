import SwiftUI

extension EnvironmentValues {
    @Entry var hasPaperGrain = true
}

extension View {
    /// The page behind the text, with a faint paper grain unless the reader turned it off.
    func paperBackground() -> some View {
        background { PaperBackground().ignoresSafeArea() }
    }
}

private struct PaperBackground: View {
    @Environment(\.hasPaperGrain) private var hasPaperGrain
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Color(uiColor: .systemBackground)
            .overlay {
                if let grain = PaperGrain.tile() {
                    grain
                        .resizable(resizingMode: .tile)
                        .foregroundStyle(colorScheme == .dark ? .white : .black)
                        .opacity(hasPaperGrain ? (colorScheme == .dark ? 0.11 : 0.09) : 0)
                }
            }
            .accessibilityHidden(true)
    }
}

/// A square of noise that repeats without seams. Its alpha holds the grain, so it can be any color.
enum PaperGrain {
    static func tile(magnifiedBy magnification: Double = 1) -> Image? {
        bitmap.map { Image(decorative: $0, scale: 2 / magnification).renderingMode(.template) }
    }

    private static let bitmap = makeTile()

    private static let side = 256

    private static func makeTile() -> CGImage? {
        var generator = SeededGenerator(state: 0x5EED)
        let noise = (0..<side * side).map { _ in Double.random(in: 0...1, using: &generator) }

        func sample(_ x: Int, _ y: Int) -> Double {
            noise[((y + side) % side) * side + (x + side) % side]
        }
        // Speckle alone looks like static. Mixing in short horizontal streaks reads as paper fiber.
        let pixels = (0..<side * side).flatMap { index -> [UInt8] in
            let (x, y) = (index % side, index / side)
            let fiber = (-3...3).reduce(0.0) { $0 + sample(x + $1, y) } / 7
            let value = 0.55 * sample(x, y) + 0.45 * min(max((fiber - 0.5) * 2.5 + 0.5, 0), 1)
            let alpha = UInt8(value * 255)
            return [alpha, alpha, alpha, alpha]
        }
        guard let provider = CGDataProvider(data: Data(pixels) as CFData) else { return nil }
        return CGImage(
            width: side, height: side, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: side * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
            provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    }
}

/// Repeatable noise, so the grain is the same on every launch.
private struct SeededGenerator: RandomNumberGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
