import SwiftUI

/// A single zen garden stone that can be dragged around the canvas.
/// Stones are drawn procedurally — no image assets needed.
struct ZenStone: Identifiable {
    let id = UUID()
    var position: CGPoint
    var size: CGFloat          // Diameter
    var rotation: Double       // Degrees
    var darkness: Double       // 0...1 — how dark the stone is
}

/// Overlay that manages all placed stones.
/// - In stone mode: tapping the sand adds a new stone.
/// - Stones can always be dragged to reposition.
struct StoneOverlay: View {
    @Binding var stones: [ZenStone]
    var isStoneMode: Bool

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Tap target for placing new stones
                if isStoneMode {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { location in
                            addStone(at: location)
                        }
                }

                // Render all stones
                ForEach($stones) { $stone in
                    StoneShape(darkness: stone.darkness)
                        .frame(width: stone.size, height: stone.size * 0.75)
                        .rotationEffect(.degrees(stone.rotation))
                        .shadow(color: .black.opacity(0.15), radius: 4, x: 2, y: 3)
                        .position(stone.position)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    stone.position = value.location
                                }
                                .onEnded { _ in
                                    HapticManager.softTap()
                                }
                        )
                }
            }
        }
        .ignoresSafeArea()
    }

    private func addStone(at location: CGPoint) {
        let newStone = ZenStone(
            position: location,
            size: CGFloat.random(in: 35...65),
            rotation: Double.random(in: 0...360),
            darkness: Double.random(in: 0.3...0.7)
        )
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            stones.append(newStone)
        }
        HapticManager.mediumThud()
    }
}

/// Draws a single stone shape — an organic oval with subtle color variation.
private struct StoneShape: View {
    let darkness: Double

    var body: some View {
        Ellipse()
            .fill(
                RadialGradient(
                    colors: [
                        Color(red: 0.62 - darkness * 0.15,
                              green: 0.58 - darkness * 0.15,
                              blue: 0.52 - darkness * 0.15),
                        Color(red: 0.48 - darkness * 0.15,
                              green: 0.44 - darkness * 0.15,
                              blue: 0.38 - darkness * 0.15)
                    ],
                    center: .init(x: 0.35, y: 0.35),
                    startRadius: 0,
                    endRadius: 40
                )
            )
            .overlay(
                // Subtle highlight on top-left
                Ellipse()
                    .fill(Color.white.opacity(0.12))
                    .scaleEffect(0.5)
                    .offset(x: -5, y: -4)
            )
    }
}
