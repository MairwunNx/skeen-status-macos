import SwiftUI

/// The colors and pace of one `StatusOrb` mood.
struct OrbPalette: Equatable {
    var base: Color
    var accent: Color
    var glow: Color
    /// 0 idles slowly, 1 ripples fast.
    var energy: Double
    /// Whether the waves move. A settled state holds still.
    var moves: Bool = true
}

/// An orb drawn by the `statusOrb` Metal shader. Its waves move only when
/// the palette asks for it, and never under Reduce Motion or while nobody
/// can see it.
struct StatusOrb: View {
    let palette: OrbPalette
    var size: CGFloat = 22
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let start = Date()

    var body: some View {
        let still = reduceMotion || !palette.moves
        TimelineView(.animation(minimumInterval: 1 / 30, paused: still)) { context in
            let time = still ? 1.0 : context.date.timeIntervalSince(start)
            Rectangle()
                .fill(.white)
                .colorEffect(ShaderLibrary.statusOrb(
                    .float2(size, size),
                    .float(time),
                    .color(palette.base),
                    .color(palette.accent),
                    .float(palette.energy)
                ))
                .frame(width: size, height: size)
        }
        .shadow(color: palette.glow.opacity(0.55), radius: size / 3)
        .accessibilityHidden(true)
    }
}
