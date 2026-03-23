import SwiftUI

struct ZenGardenView: View {
    // Canvas state
    @State private var shouldClearCanvas = false
    @State private var isResetting = false
    @State private var sandSeed: Int = 0

    // Tool state
    @State private var selectedTool: RakeTool = .medium
    @State private var isStoneMode = false
    @State private var stones: [ZenStone] = []

    // UI state
    @State private var showHint = true
    @State private var toolbarVisible = false
    @State private var gardenOpacity: Double = 0

    // Shake detection
    @StateObject private var shakeDetector = ShakeDetector()

    // Sound
    @State private var soundManager = AmbientSoundManager()

    var body: some View {
        ZStack {
            // Layer 1: Sand background
            SandBackgroundView(seed: sandSeed)

            // Layer 2: PencilKit drawing canvas with subtle blur for soft grooves
            PencilCanvasView(
                clearCanvas: $shouldClearCanvas,
                currentTool: selectedTool,
                isDrawingEnabled: !isStoneMode,
                onCleared: {
                    sandSeed += 1
                },
                onFirstStroke: {
                    HapticManager.softTouch()
                }
            )
            .blur(radius: 0.3)

            // Layer 3: Stones overlay
            StoneOverlay(
                stones: $stones,
                isStoneMode: isStoneMode
            )

            // Layer 4: Wind sweep reset animation
            SandResetOverlay(
                isAnimating: $isResetting,
                onComplete: {
                    HapticManager.success()
                }
            )

            // Layer 5: Hint text
            if showHint {
                VStack {
                    Spacer()
                    Text("Draw to rake  \u{00B7}  Shake to reset")
                        .font(.system(size: 14, weight: .light, design: .serif))
                        .foregroundColor(Color(red: 0.55, green: 0.48, blue: 0.38).opacity(0.5))
                        .padding(.bottom, 100)
                }
                .transition(.opacity)
                .allowsHitTesting(false)
            }

            // Layer 6: Floating toolbar
            VStack {
                Spacer()
                if toolbarVisible {
                    RakeToolbar(
                        selectedTool: $selectedTool,
                        isStoneMode: $isStoneMode,
                        onReset: {
                            triggerReset()
                        }
                    )
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding(.bottom, 30)
                }
            }
        }
        .opacity(gardenOpacity)
        .ignoresSafeArea()
        .onAppear {
            // Gentle fade-in when garden appears
            withAnimation(.easeIn(duration: 1.0)) {
                gardenOpacity = 1.0
            }

            // Start ambient wind sound
            soundManager.startAmbient()

            shakeDetector.startMonitoring {
                triggerReset()
            }

            // Fade in toolbar
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.easeOut(duration: 0.6)) {
                    toolbarVisible = true
                }
            }

            // Hide hint
            DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                withAnimation(.easeOut(duration: 1.0)) {
                    showHint = false
                }
            }
        }
        .onDisappear {
            shakeDetector.stopMonitoring()
            soundManager.stop()
        }
    }

    private func triggerReset() {
        guard !isResetting else { return }
        HapticManager.windSweep()
        soundManager.playWhoosh()
        isResetting = true

        // Clear canvas midway through the sweep
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            shouldClearCanvas = true
            withAnimation(.easeOut(duration: 0.3)) {
                stones.removeAll()
            }
        }
    }
}
