import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

struct SandBackgroundView: View {
    var seed: Int = 0

    var body: some View {
        ZStack {
            // Layer 1: Warm sand gradient base
            LinearGradient(
                colors: [
                    Color(red: 0.94, green: 0.90, blue: 0.82),
                    Color(red: 0.90, green: 0.86, blue: 0.77),
                    Color(red: 0.87, green: 0.82, blue: 0.73)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Layer 2: CIFilter noise grain texture (actually visible)
            SandGrainImage(seed: seed)
                .ignoresSafeArea()

            // Layer 3: Pre-raked horizontal lines
            GeometryReader { geometry in
                Canvas { context, size in
                    var rng = SeededRandom(seed: UInt64(seed &+ 99))
                    let lineSpacing: CGFloat = 14
                    var y: CGFloat = lineSpacing
                    while y < size.height {
                        var path = Path()
                        path.move(to: CGPoint(x: 0, y: y))

                        var x: CGFloat = 0
                        while x < size.width {
                            let nextX = x + CGFloat.random(in: 12...30, using: &rng)
                            let nextY = y + CGFloat.random(in: -0.5...0.5, using: &rng)
                            path.addLine(to: CGPoint(x: min(nextX, size.width), y: nextY))
                            x = nextX
                        }

                        context.stroke(
                            path,
                            with: .color(Color(red: 0.78, green: 0.73, blue: 0.64).opacity(0.18)),
                            lineWidth: 0.5
                        )
                        y += lineSpacing
                    }
                }
            }
            .ignoresSafeArea()

            // Layer 4: Directional lighting (sun from top-left)
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.white.opacity(0.18),
                    Color.clear,
                    Color.black.opacity(0.10)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .blendMode(.overlay)
            .ignoresSafeArea()

            // Layer 5: Subtle warm vignette
            RadialGradient(
                colors: [
                    Color.clear,
                    Color(red: 0.45, green: 0.38, blue: 0.28).opacity(0.08)
                ],
                center: .center,
                startRadius: 100,
                endRadius: 600
            )
            .ignoresSafeArea()
        }
    }
}

/// Generates a visible sand grain texture using CIFilter noise.
/// This produces an actual grainy image — not invisible sub-pixel dots.
private struct SandGrainImage: View {
    let seed: Int

    var body: some View {
        GeometryReader { geometry in
            if let image = generateSandTexture(
                size: geometry.size,
                seed: seed
            ) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            }
        }
    }

    private func generateSandTexture(size: CGSize, seed: Int) -> UIImage? {
        let scale = UIScreen.main.scale
        let pixelWidth = Int(size.width * scale)
        let pixelHeight = Int(size.height * scale)
        guard pixelWidth > 0, pixelHeight > 0 else { return nil }

        let context = CIContext()

        // Generate random noise
        let noiseFilter = CIFilter.randomGenerator()
        guard let noiseOutput = noiseFilter.outputImage else { return nil }

        // Crop to our size
        let cropped = noiseOutput.cropped(to: CGRect(
            x: seed * 100, y: seed * 100,
            width: pixelWidth, height: pixelHeight
        ))

        // Tint to sand color: desaturate and color-shift
        let colorMatrix = CIFilter.colorMatrix()
        colorMatrix.inputImage = cropped
        // Reduce to near-grayscale with warm sand tint
        colorMatrix.rVector = CIVector(x: 0.15, y: 0.05, z: 0.02, w: 0)
        colorMatrix.gVector = CIVector(x: 0.05, y: 0.13, z: 0.02, w: 0)
        colorMatrix.bVector = CIVector(x: 0.03, y: 0.03, z: 0.10, w: 0)
        colorMatrix.aVector = CIVector(x: 0, y: 0, z: 0, w: 0.15)
        colorMatrix.biasVector = CIVector(x: 0, y: 0, z: 0, w: 0)
        guard let tintedOutput = colorMatrix.outputImage else { return nil }

        guard let cgImage = context.createCGImage(tintedOutput, from: tintedOutput.extent) else {
            return nil
        }

        return UIImage(cgImage: cgImage, scale: scale, orientation: .up)
    }
}

struct SeededRandom: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed == 0 ? 1 : seed
    }

    mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}
