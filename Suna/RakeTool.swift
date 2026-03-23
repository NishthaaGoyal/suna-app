import SwiftUI
import PencilKit

enum RakeTool: String, CaseIterable, Identifiable {
    case thin
    case medium
    case broad
    case eraser

    var id: String { rawValue }

    var label: String {
        switch self {
        case .thin:   return "Fine"
        case .medium: return "Rake"
        case .broad:  return "Broad"
        case .eraser: return "Smooth"
        }
    }

    var iconName: String {
        switch self {
        case .thin:   return "line.diagonal"
        case .medium: return "line.3.horizontal"
        case .broad:  return "paintbrush.pointed"
        case .eraser: return "eraser"
        }
    }

    var pkTool: PKTool {
        switch self {
        case .thin:
            // Darker, low opacity — like a fine single-tine rake
            let color = UIColor(red: 0.45, green: 0.38, blue: 0.28, alpha: 0.55)
            return PKInkingTool(.pen, color: color, width: 2)
        case .medium:
            // Standard groove — slightly transparent, natural depth
            let color = UIColor(red: 0.50, green: 0.42, blue: 0.32, alpha: 0.65)
            return PKInkingTool(.pen, color: color, width: 6)
        case .broad:
            // Wide sweep — lower opacity for soft wash effect
            let color = UIColor(red: 0.52, green: 0.45, blue: 0.35, alpha: 0.30)
            return PKInkingTool(.marker, color: color, width: 22)
        case .eraser:
            return PKEraserTool(.bitmap, width: 35)
        }
    }
}
