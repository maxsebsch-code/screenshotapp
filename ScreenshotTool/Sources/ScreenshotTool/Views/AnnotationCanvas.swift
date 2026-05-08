import SwiftUI

// MARK: - Annotation Canvas Overlay

struct AnnotationCanvas: View {
    @ObservedObject var state: CanvasState
    var imageSize: CGSize

    @State private var drawStart: CGPoint = .zero
    @State private var drawCurrent: CGPoint = .zero
    @State private var isDrawing = false
    @State private var penPoints: [CGPoint] = []
    @State private var showingTextInput = false
    @State private var textInputPoint: CGPoint = .zero
    @State private var pendingText = ""
    @State private var numberCounter = 1

    var body: some View {
        ZStack {
            // Render existing annotations
            ForEach(state.annotations) { annotation in
                AnnotationView(annotation: annotation, isSelected: state.selectedAnnotationID == annotation.id)
                    .onTapGesture {
                        if state.activeTool == .select {
                            state.selectedAnnotationID = annotation.id
                        }
                    }
            }

            // Live preview while drawing
            if isDrawing {
                livePreview
            }

            // Transparent gesture capture layer
            Color.clear
                .contentShape(Rectangle())
                .gesture(drawGesture)
        }
        .sheet(isPresented: $showingTextInput) {
            TextInputSheet(text: $pendingText) { confirmed in
                if confirmed && !pendingText.isEmpty {
                    let annotation = Annotation(
                        type: .text(content: pendingText, fontSize: 18),
                        frame: CGRect(origin: textInputPoint, size: CGSize(width: 200, height: 40)),
                        color: state.activeColor,
                        strokeWidth: state.strokeWidth,
                        text: pendingText,
                        points: [],
                        numberValue: 0,
                        rotation: .zero
                    )
                    state.addAnnotation(annotation)
                    pendingText = ""
                }
            }
        }
    }

    @ViewBuilder
    private var livePreview: some View {
        let rect = CGRect(
            x: min(drawStart.x, drawCurrent.x),
            y: min(drawStart.y, drawCurrent.y),
            width: abs(drawCurrent.x - drawStart.x),
            height: abs(drawCurrent.y - drawStart.y)
        )

        switch state.activeTool {
        case .arrow:
            ArrowShape(from: drawStart, to: drawCurrent)
                .stroke(state.activeColor, style: StrokeStyle(lineWidth: state.strokeWidth, lineCap: .round))

        case .rectangle:
            Rectangle()
                .stroke(state.activeColor, lineWidth: state.strokeWidth)
                .frame(width: rect.width, height: rect.height)
                .position(x: rect.midX, y: rect.midY)

        case .circle:
            Ellipse()
                .stroke(state.activeColor, lineWidth: state.strokeWidth)
                .frame(width: rect.width, height: rect.height)
                .position(x: rect.midX, y: rect.midY)

        case .highlight:
            Rectangle()
                .fill(state.activeColor.opacity(0.35))
                .frame(width: rect.width, height: rect.height)
                .position(x: rect.midX, y: rect.midY)

        case .pen:
            Path { path in
                if let first = penPoints.first {
                    path.move(to: first)
                    for pt in penPoints.dropFirst() {
                        path.addLine(to: pt)
                    }
                }
            }
            .stroke(state.activeColor, style: StrokeStyle(lineWidth: state.strokeWidth, lineCap: .round, lineJoin: .round))

        case .blur:
            Rectangle()
                .fill(.ultraThinMaterial)
                .frame(width: rect.width, height: rect.height)
                .position(x: rect.midX, y: rect.midY)
                .overlay(
                    Rectangle()
                        .stroke(state.activeColor.opacity(0.4), lineWidth: 1)
                        .frame(width: rect.width, height: rect.height)
                )

        default:
            EmptyView()
        }
    }

    private var drawGesture: some Gesture {
        DragGesture(minimumDistance: 2)
            .onChanged { value in
                if !isDrawing {
                    drawStart = value.startLocation
                    state.selectedAnnotationID = nil
                }
                isDrawing = true
                drawCurrent = value.location

                if state.activeTool == .pen {
                    penPoints.append(value.location)
                }
            }
            .onEnded { value in
                isDrawing = false
                let endPt = value.location
                commitAnnotation(from: drawStart, to: endPt)
                penPoints = []
            }
            .simultaneously(with: TapGesture().onEnded {
                if state.activeTool == .text {
                    // Text handled via drag end with zero movement
                }
            })
    }

    private func commitAnnotation(from start: CGPoint, to end: CGPoint) {
        let rect = CGRect(
            x: min(start.x, end.x),
            y: min(start.y, end.y),
            width: abs(end.x - start.x),
            height: abs(end.y - start.y)
        )

        guard rect.width > 4 || rect.height > 4 ||
              state.activeTool == .text ||
              state.activeTool == .number else { return }

        switch state.activeTool {
        case .select:
            break

        case .arrow:
            let a = Annotation(
                type: .arrow(from: start, to: end),
                frame: rect,
                color: state.activeColor,
                strokeWidth: state.strokeWidth,
                text: "",
                points: [start, end],
                numberValue: 0,
                rotation: .zero
            )
            state.addAnnotation(a)

        case .rectangle:
            let a = Annotation(
                type: .rectangle(rect: rect, filled: false),
                frame: rect,
                color: state.activeColor,
                strokeWidth: state.strokeWidth,
                text: "",
                points: [],
                numberValue: 0,
                rotation: .zero
            )
            state.addAnnotation(a)

        case .circle:
            let a = Annotation(
                type: .circle(rect: rect, filled: false),
                frame: rect,
                color: state.activeColor,
                strokeWidth: state.strokeWidth,
                text: "",
                points: [],
                numberValue: 0,
                rotation: .zero
            )
            state.addAnnotation(a)

        case .highlight:
            let a = Annotation(
                type: .highlight(rect: rect),
                frame: rect,
                color: state.activeColor,
                strokeWidth: state.strokeWidth,
                text: "",
                points: [],
                numberValue: 0,
                rotation: .zero
            )
            state.addAnnotation(a)

        case .text:
            textInputPoint = start
            showingTextInput = true

        case .pen:
            let captured = penPoints
            let a = Annotation(
                type: .pen(points: captured),
                frame: rect,
                color: state.activeColor,
                strokeWidth: state.strokeWidth,
                text: "",
                points: captured,
                numberValue: 0,
                rotation: .zero
            )
            state.addAnnotation(a)

        case .blur:
            let a = Annotation(
                type: .blur(rect: rect),
                frame: rect,
                color: state.activeColor,
                strokeWidth: state.strokeWidth,
                text: "",
                points: [],
                numberValue: 0,
                rotation: .zero
            )
            state.addAnnotation(a)

        case .number:
            let a = Annotation(
                type: .number(value: numberCounter),
                frame: CGRect(origin: start, size: CGSize(width: 32, height: 32)),
                color: state.activeColor,
                strokeWidth: state.strokeWidth,
                text: "\(numberCounter)",
                points: [start],
                numberValue: numberCounter,
                rotation: .zero
            )
            state.addAnnotation(a)
            numberCounter += 1
        }
    }
}

// MARK: - Individual Annotation Renderer

struct AnnotationView: View {
    let annotation: Annotation
    let isSelected: Bool

    var body: some View {
        ZStack {
            switch annotation.type {
            case .arrow(let from, let to):
                ArrowShape(from: from, to: to)
                    .stroke(annotation.color,
                            style: StrokeStyle(lineWidth: annotation.strokeWidth, lineCap: .round))
                    .shadow(color: annotation.color.opacity(0.3), radius: 4)

            case .rectangle(let rect, _):
                Rectangle()
                    .stroke(annotation.color, lineWidth: annotation.strokeWidth)
                    .frame(width: rect.width, height: rect.height)
                    .position(x: rect.midX, y: rect.midY)
                    .shadow(color: annotation.color.opacity(0.3), radius: 4)

            case .circle(let rect, _):
                Ellipse()
                    .stroke(annotation.color, lineWidth: annotation.strokeWidth)
                    .frame(width: rect.width, height: rect.height)
                    .position(x: rect.midX, y: rect.midY)
                    .shadow(color: annotation.color.opacity(0.3), radius: 4)

            case .highlight(let rect):
                Rectangle()
                    .fill(annotation.color.opacity(0.35))
                    .frame(width: rect.width, height: rect.height)
                    .position(x: rect.midX, y: rect.midY)

            case .text(let content, let fontSize):
                Text(content)
                    .font(.system(size: fontSize, weight: .semibold))
                    .foregroundColor(annotation.color)
                    .shadow(color: .black.opacity(0.5), radius: 2)
                    .position(x: annotation.frame.midX, y: annotation.frame.midY)

            case .pen(let points):
                Path { path in
                    guard let first = points.first else { return }
                    path.move(to: first)
                    for pt in points.dropFirst() { path.addLine(to: pt) }
                }
                .stroke(annotation.color,
                        style: StrokeStyle(lineWidth: annotation.strokeWidth,
                                           lineCap: .round, lineJoin: .round))

            case .blur(let rect):
                RoundedRectangle(cornerRadius: 6)
                    .fill(.ultraThinMaterial)
                    .frame(width: rect.width, height: rect.height)
                    .position(x: rect.midX, y: rect.midY)

            case .number(let value):
                NumberBadge(value: value, color: annotation.color)
                    .position(x: annotation.frame.midX, y: annotation.frame.midY)
            }

            // Selection ring
            if isSelected {
                Rectangle()
                    .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 1.5, dash: [5]))
                    .frame(width: annotation.frame.width + 8, height: annotation.frame.height + 8)
                    .position(x: annotation.frame.midX, y: annotation.frame.midY)
            }
        }
    }
}

// MARK: - Arrow Shape

struct ArrowShape: Shape {
    let from: CGPoint
    let to: CGPoint

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: from)
        path.addLine(to: to)

        let angle = atan2(to.y - from.y, to.x - from.x)
        let headLen: CGFloat = 16
        let headAngle: CGFloat = .pi / 6

        let p1 = CGPoint(
            x: to.x - headLen * cos(angle - headAngle),
            y: to.y - headLen * sin(angle - headAngle)
        )
        let p2 = CGPoint(
            x: to.x - headLen * cos(angle + headAngle),
            y: to.y - headLen * sin(angle + headAngle)
        )
        path.move(to: to)
        path.addLine(to: p1)
        path.move(to: to)
        path.addLine(to: p2)

        return path
    }
}

// MARK: - Number Badge

struct NumberBadge: View {
    let value: Int
    let color: Color

    var body: some View {
        ZStack {
            Circle()
                .fill(color)
                .frame(width: 28, height: 28)
                .shadow(color: color.opacity(0.5), radius: 4)
            Text("\(value)")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
        }
    }
}

// MARK: - Text Input Sheet

struct TextInputSheet: View {
    @Binding var text: String
    let onDismiss: (Bool) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            Text("Add Text Annotation")
                .font(.headline)

            TextField("Enter text...", text: $text)
                .textFieldStyle(.roundedBorder)
                .onSubmit {
                    onDismiss(true)
                    dismiss()
                }

            HStack {
                Button("Cancel") {
                    onDismiss(false)
                    dismiss()
                }
                Spacer()
                Button("Add") {
                    onDismiss(true)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(24)
        .frame(width: 320)
    }
}
