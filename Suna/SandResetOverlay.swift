import SwiftUI

/// Wind sweep reset animation.
/// Instead of an expanding circle, a translucent gradient sweeps
/// across the screen from left to right — like wind smoothing the sand.
struct SandResetOverlay: View {
    @Binding var isAnimating: Bool
    var onComplete: (() -> Void)?

    @State private var sweepOffset: CGFloat = 0
    @State private var sweepOpacity: Double = 0

    private let sandColor = Color(red: 0.93, green: 0.89, blue: 0.81)

    var body: some View {
        GeometryReader { geometry in
            if isAnimating {
                ZStack {
                    // Full sand-colored backdrop that fades in then out
                    Rectangle()
                        .fill(sandColor)
                        .opacity(sweepOpacity * 0.7)

                    // The wind sweep band
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    .clear,
                                    Color.white.opacity(0.25),
                                    sandColor.opacity(0.9),
                                    sandColor,
                                    sandColor.opacity(0.9),
                                    Color.white.opacity(0.25),
                                    .clear
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * 0.6)
                        .offset(x: sweepOffset)
                        .opacity(sweepOpacity)

                    // Subtle horizontal wind lines traveling with the sweep
                    ForEach(0..<8, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 0.5)
                            .fill(Color.white.opacity(0.12))
                            .frame(
                                width: CGFloat.random(in: 60...140),
                                height: 0.5
                            )
                            .offset(
                                x: sweepOffset + CGFloat(i % 3) * 20,
                                y: CGFloat(i) * (geometry.size.height / 9) - geometry.size.height / 2
                            )
                            .opacity(sweepOpacity * 0.8)
                    }
                }
                .onAppear {
                    startSweep(screenWidth: geometry.size.width)
                }
                .allowsHitTesting(false)
            }
        }
        .ignoresSafeArea()
    }

    private func startSweep(screenWidth: CGFloat) {
        let startX = -screenWidth
        let endX = screenWidth

        // Initialize off-screen left
        sweepOffset = startX
        sweepOpacity = 0

        // Fade in quickly
        withAnimation(.easeIn(duration: 0.15)) {
            sweepOpacity = 1.0
        }

        // Sweep across
        withAnimation(.easeInOut(duration: 0.6)) {
            sweepOffset = endX
        }

        // Fade out after sweep passes
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.easeOut(duration: 0.4)) {
                sweepOpacity = 0.0
            }
        }

        // Cleanup
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.95) {
            sweepOffset = 0
            isAnimating = false
            onComplete?()
        }
    }
}
