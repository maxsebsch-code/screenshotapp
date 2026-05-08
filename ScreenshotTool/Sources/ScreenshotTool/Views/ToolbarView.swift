import SwiftUI

// MARK: - Annotation Toolbar

struct AnnotationToolbar: View {
    @ObservedObject var state: CanvasState

    private let annotationColors: [Color] = [
        Color(hex: "#FF3B30"), // Red
        Color(hex: "#FF9500"), // Orange
        Color(hex: "#FFCC00"), // Yellow
        Color(hex: "#34C759"), // Green
        Color(hex: "#007AFF"), // Blue
        Color(hex: "#AF52DE"), // Purple
        Color(hex: "#FFFFFF"), // White
        Color(hex: "#1C1C1E"), // Black
    ]

    var body: some View {
        HStack(spacing: 0) {
            // Tool buttons
            HStack(spacing: 2) {
                ForEach(AnnotationTool.allCases) { tool in
                    ToolButton(
                        icon: tool.rawValue,
                        label: tool.label,
                        isActive: state.activeTool == tool
                    ) {
                        state.activeTool = tool
                        state.selectedAnnotationID = nil
                    }
                }
            }
            .padding(4)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))

            Spacer().frame(width: 12)

            // Color palette
            HStack(spacing: 4) {
                ForEach(annotationColors, id: \.self) { color in
                    ColorSwatch(color: color, isSelected: color == state.activeColor) {
                        state.activeColor = color
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))

            Spacer().frame(width: 12)

            // Stroke width
            HStack(spacing: 8) {
                Image(systemName: "lineweight")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Slider(value: $state.strokeWidth, in: 1...12)
                    .frame(width: 80)

                Text(String(format: "%.0f", state.strokeWidth))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .frame(width: 20)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))

            Spacer().frame(width: 12)

            // Edit actions
            HStack(spacing: 2) {
                ToolButton(icon: "arrow.uturn.backward", label: "Undo", isActive: false) {
                    state.undo()
                }
                ToolButton(icon: "arrow.uturn.forward", label: "Redo", isActive: false) {
                    state.redo()
                }
                if state.selectedAnnotationID != nil {
                    ToolButton(icon: "trash", label: "Delete", isActive: false) {
                        state.deleteSelected()
                    }
                    .foregroundStyle(.red)
                }
            }
            .padding(4)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }
}

// MARK: - Tool Button

struct ToolButton: View {
    let icon: String
    let label: String
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: isActive ? .semibold : .regular))
                    .frame(width: 28, height: 22)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 5)
            .background(isActive ? Color.accentColor.opacity(0.15) : Color.clear,
                        in: RoundedRectangle(cornerRadius: 7))
            .foregroundStyle(isActive ? Color.accentColor : Color.primary)
        }
        .buttonStyle(.plain)
        .help(label)
    }
}

// MARK: - Color Swatch

struct ColorSwatch: View {
    let color: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Circle()
                .fill(color)
                .frame(width: 20, height: 20)
                .overlay(
                    Circle()
                        .stroke(isSelected ? Color.accentColor : Color.primary.opacity(0.2), lineWidth: isSelected ? 2.5 : 1)
                )
                .shadow(color: color.opacity(0.4), radius: isSelected ? 4 : 1)
                .scaleEffect(isSelected ? 1.15 : 1.0)
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.2), value: isSelected)
    }
}
