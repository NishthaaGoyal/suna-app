import SwiftUI

/// A minimal floating toolbar at the bottom of the screen.
/// Shows rake tool options and a reset button.
/// Appears as a translucent capsule — blends with the sand aesthetic.
struct RakeToolbar: View {
    @Binding var selectedTool: RakeTool
    @Binding var isStoneMode: Bool
    var onReset: () -> Void

    private let inkColor = Color(red: 0.35, green: 0.30, blue: 0.25)
    private let bgColor = Color(red: 0.93, green: 0.89, blue: 0.81)

    var body: some View {
        HStack(spacing: 6) {
            // Rake tools
            ForEach(RakeTool.allCases) { tool in
                ToolButton(
                    iconName: tool.iconName,
                    label: tool.label,
                    isSelected: !isStoneMode && selectedTool == tool,
                    inkColor: inkColor
                ) {
                    isStoneMode = false
                    selectedTool = tool
                    HapticManager.softTap()
                }
            }

            Divider()
                .frame(height: 28)
                .overlay(inkColor.opacity(0.2))
                .padding(.horizontal, 4)

            // Stone placement mode
            ToolButton(
                iconName: "circle.fill",
                label: "Stone",
                isSelected: isStoneMode,
                inkColor: inkColor
            ) {
                isStoneMode.toggle()
                HapticManager.softTap()
            }

            Divider()
                .frame(height: 28)
                .overlay(inkColor.opacity(0.2))
                .padding(.horizontal, 4)

            // Reset button
            Button {
                onReset()
            } label: {
                VStack(spacing: 2) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 18, weight: .light))
                        .foregroundColor(inkColor.opacity(0.6))
                    Text("Reset")
                        .font(.system(size: 9, weight: .light))
                        .foregroundColor(inkColor.opacity(0.4))
                }
                .frame(width: 44, height: 44)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(bgColor.opacity(0.85))
                .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
        )
    }
}

/// Individual tool button in the toolbar
private struct ToolButton: View {
    let iconName: String
    let label: String
    let isSelected: Bool
    let inkColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Image(systemName: iconName)
                    .font(.system(size: 18, weight: isSelected ? .medium : .light))
                    .foregroundColor(isSelected ? inkColor : inkColor.opacity(0.4))
                Text(label)
                    .font(.system(size: 9, weight: .light))
                    .foregroundColor(isSelected ? inkColor.opacity(0.8) : inkColor.opacity(0.3))
            }
            .frame(width: 44, height: 44)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? inkColor.opacity(0.1) : .clear)
            )
        }
    }
}
