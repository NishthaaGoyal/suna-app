import SwiftUI
import PencilKit

struct PencilCanvasView: UIViewRepresentable {
    @Binding var clearCanvas: Bool
    var currentTool: RakeTool
    var isDrawingEnabled: Bool
    var onCleared: (@MainActor () -> Void)?
    var onFirstStroke: (@MainActor () -> Void)?

    func makeUIView(context: Context) -> PKCanvasView {
        let canvas = PKCanvasView()
        canvas.backgroundColor = .clear
        canvas.isOpaque = false
        canvas.drawingPolicy = .anyInput
        canvas.isScrollEnabled = false
        canvas.isRulerActive = false
        canvas.tool = currentTool.pkTool
        canvas.delegate = context.coordinator
        return canvas
    }

    func updateUIView(_ canvas: PKCanvasView, context: Context) {
        canvas.tool = currentTool.pkTool
        canvas.isUserInteractionEnabled = isDrawingEnabled

        if clearCanvas {
            canvas.drawing = PKDrawing()
            context.coordinator.hasDrawn = false
            DispatchQueue.main.async {
                clearCanvas = false
                onCleared?()
            }
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onFirstStroke: onFirstStroke)
    }

    class Coordinator: NSObject, PKCanvasViewDelegate {
        var hasDrawn = false
        let onFirstStroke: (@MainActor () -> Void)?

        init(onFirstStroke: (@MainActor () -> Void)?) {
            self.onFirstStroke = onFirstStroke
        }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            if !hasDrawn && !canvasView.drawing.strokes.isEmpty {
                hasDrawn = true
                onFirstStroke?()
            }
        }
    }
}
