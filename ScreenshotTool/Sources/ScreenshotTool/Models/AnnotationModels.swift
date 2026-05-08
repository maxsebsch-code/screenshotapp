import SwiftUI

// MARK: - Annotation Tool Types

enum AnnotationTool: String, CaseIterable, Identifiable {
    case select = "cursor.arrow"
    case arrow = "arrow.up.right"
    case rectangle = "rectangle"
    case circle = "circle"
    case highlight = "highlighter"
    case text = "textformat"
    case pen = "pencil"
    case blur = "drop.halffull"
    case number = "number.circle"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .select: return "Select"
        case .arrow: return "Arrow"
        case .rectangle: return "Rectangle"
        case .circle: return "Circle"
        case .highlight: return "Highlight"
        case .text: return "Text"
        case .pen: return "Pen"
        case .blur: return "Blur"
        case .number: return "Number"
        }
    }
}

// MARK: - Annotation Models

struct Annotation: Identifiable {
    let id = UUID()
    var type: AnnotationType
    var frame: CGRect
    var color: Color
    var strokeWidth: CGFloat
    var text: String
    var points: [CGPoint]
    var numberValue: Int
    var rotation: Angle
}

enum AnnotationType {
    case arrow(from: CGPoint, to: CGPoint)
    case rectangle(rect: CGRect, filled: Bool)
    case circle(rect: CGRect, filled: Bool)
    case highlight(rect: CGRect)
    case text(content: String, fontSize: CGFloat)
    case pen(points: [CGPoint])
    case blur(rect: CGRect)
    case number(value: Int)
}

// MARK: - Canvas State

class CanvasState: ObservableObject {
    @Published var annotations: [Annotation] = []
    @Published var selectedAnnotationID: UUID?
    @Published var activeColor: Color = .red
    @Published var strokeWidth: CGFloat = 3
    @Published var activeTool: AnnotationTool = .arrow

    // Undo stack
    private var history: [[Annotation]] = []
    private var redoStack: [[Annotation]] = []

    func pushUndo() {
        history.append(annotations)
        redoStack.removeAll()
    }

    func undo() {
        guard let previous = history.popLast() else { return }
        redoStack.append(annotations)
        annotations = previous
    }

    func redo() {
        guard let next = redoStack.popLast() else { return }
        history.append(annotations)
        annotations = next
    }

    func deleteSelected() {
        guard let id = selectedAnnotationID else { return }
        pushUndo()
        annotations.removeAll { $0.id == id }
        selectedAnnotationID = nil
    }

    func addAnnotation(_ annotation: Annotation) {
        pushUndo()
        annotations.append(annotation)
    }

    func updateAnnotation(_ annotation: Annotation) {
        if let index = annotations.firstIndex(where: { $0.id == annotation.id }) {
            annotations[index] = annotation
        }
    }
}

// MARK: - Export Settings

struct ExportSettings {
    var preset: FlinkPreset = FlinkPalette.presets[0]
    var padding: CGFloat = 60
    var cornerRadius: CGFloat = 12
    var shadowRadius: CGFloat = 40
    var shadowOpacity: Double = 0.4
    var insetScale: CGFloat = 0.85
    var useInset: Bool = true
    var useBackground: Bool = true
}
