import SwiftUI

// MARK: - Annotation Toolbar (vertical right-panel layout)

private let flinkPink   = Color(hex: "#E5007D")
private let flinkNavy   = Color(hex: "#1A1A6C")
private let flinkBg     = Color(hex: "#F2F2F2")
private let flinkBorder = Color(hex: "#E8E8E8")

struct AnnotationToolbar: View {
    @ObservedObject var state: CanvasState

    private let annotationColors: [Color] = [
        Color(hex: "#E5007D"), // Flink Pink
        Color(hex: "#C0006A"), // Flink Pink Dark
        Color(hex: "#1A1A6C"), // Flink Navy
        Color(hex: "#2D2D8F"), // Flink Navy Light
        Color(hex: "#FFD000"), // Flink Yellow
        Color(hex: "#2ECC71"), // Success Green
        Color(hex: "#FFFFFF"), // White
        Color(hex: "#1A1A1A"), // Black
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // ── Tools ─────────────────────────────────────
            PanelSection(title: "Tools") {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 44), spacing: 4)],
                    spacing: 4
                ) {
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
            }

            panelDivider

            // ── Color ─────────────────────────────────────
            PanelSection(title: "Color") {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 28), spacing: 8)],
                    spacing: 8
                ) {
                    ForEach(annotationColors, id: \.self) { color in
                        ColorSwatch(color: color, isSelected: color == state.activeColor) {
                            state.activeColor = color
                        }
                    }
                }
            }

            panelDivider

            // ── Stroke ────────────────────────────────────
            PanelSection(title: "Stroke") {
                HStack(spacing: 8) {
                    Image(systemName: "lineweight")
                        .font(.caption)
                        .foregroundStyle(Color(hex: "#888888"))

                    Slider(value: $state.strokeWidth, in: 1...12)
                        .tint(flinkPink)

                    Text(String(format: "%.0fpx", state.strokeWidth))
                        .font(.system(size: 11, weight: .medium).monospacedDigit())
                        .foregroundStyle(Color(hex: "#888888"))
                        .frame(width: 30, alignment: .trailing)
                }
            }

            panelDivider

            // ── Edit ──────────────────────────────────────
            PanelSection(title: "Edit") {
                HStack(spacing: 4) {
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
                    Spacer()
                }
            }
        }
    }

    private var panelDivider: some View {
        Divider()
            .padding(.horizontal, 12)
    }
}

// MARK: - Panel Section

struct PanelSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Color(hex: "#1A1A6C"))
                .tracking(0.8)

            content()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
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
            Image(systemName: icon)
                .font(.system(size: 14, weight: isActive ? .semibold : .regular))
                .frame(width: 32, height: 28)
                .background(
                    isActive ? Color(hex: "#E5007D").opacity(0.12) : Color.clear,
                    in: RoundedRectangle(cornerRadius: 7)
                )
                .foregroundStyle(isActive ? Color(hex: "#E5007D") : Color(hex: "#1A1A1A").opacity(0.75))
                .overlay(
                    RoundedRectangle(cornerRadius: 7)
                        .stroke(isActive ? Color(hex: "#E5007D").opacity(0.3) : Color.clear, lineWidth: 1)
                )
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
                .frame(width: 26, height: 26)
                .overlay(
                    Circle()
                        .stroke(
                            isSelected ? Color(hex: "#E5007D") : Color.primary.opacity(0.18),
                            lineWidth: isSelected ? 2.5 : 1
                        )
                )
                .shadow(color: color.opacity(0.35), radius: isSelected ? 4 : 1)
                .scaleEffect(isSelected ? 1.15 : 1.0)
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.2), value: isSelected)
    }
}
