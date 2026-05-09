import SwiftUI

// Flink Design System — Color Presets for screenshot backgrounds and annotations
struct FlinkPreset: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let background: FlinkBackground
    let accentColor: Color

    static func == (lhs: FlinkPreset, rhs: FlinkPreset) -> Bool {
        lhs.id == rhs.id
    }
}

enum FlinkBackground: Equatable {
    case solidColor(Color)
    case gradient(Color, Color, angle: Double)
    case mesh([Color])
}

extension FlinkBackground {
    @ViewBuilder
    func view() -> some View {
        switch self {
        case .solidColor(let color):
            color
        case .gradient(let from, let to, let angle):
            LinearGradient(
                colors: [from, to],
                startPoint: UnitPoint(x: cos(angle * .pi / 180) * 0.5 + 0.5,
                                     y: sin(angle * .pi / 180) * 0.5 + 0.5),
                endPoint: UnitPoint(x: cos((angle + 180) * .pi / 180) * 0.5 + 0.5,
                                   y: sin((angle + 180) * .pi / 180) * 0.5 + 0.5)
            )
        case .mesh(let colors):
            LinearGradient(
                colors: colors,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

struct FlinkPalette {
    static let presets: [FlinkPreset] = [
        // ─── Flink Brand ──────────────────────────────────
        FlinkPreset(
            name: "Flink Pink",
            background: .gradient(Color(hex: "#E5007D"), Color(hex: "#C0006A"), angle: 135),
            accentColor: Color(hex: "#FFFFFF")
        ),
        FlinkPreset(
            name: "Flink Navy",
            background: .gradient(Color(hex: "#1A1A6C"), Color(hex: "#2D2D8F"), angle: 160),
            accentColor: Color(hex: "#FFFFFF")
        ),
        FlinkPreset(
            name: "Flink Brand",
            background: .gradient(Color(hex: "#1A1A6C"), Color(hex: "#E5007D"), angle: 135),
            accentColor: Color(hex: "#FFD000")
        ),
        FlinkPreset(
            name: "Navy Gold",
            background: .gradient(Color(hex: "#1A1A6C"), Color(hex: "#FFD000"), angle: 120),
            accentColor: Color(hex: "#FFFFFF")
        ),
        FlinkPreset(
            name: "Pink Light",
            background: .gradient(Color(hex: "#FFE0F0"), Color(hex: "#FFF0F7"), angle: 160),
            accentColor: Color(hex: "#C0006A")
        ),
        FlinkPreset(
            name: "Flink Light",
            background: .solidColor(Color(hex: "#F2F2F2")),
            accentColor: Color(hex: "#1A1A6C")
        ),
        FlinkPreset(
            name: "Flink Dark",
            background: .solidColor(Color(hex: "#1A1A1A")),
            accentColor: Color(hex: "#E5007D")
        ),
        // ─── Scenic ───────────────────────────────────────
        FlinkPreset(
            name: "Ocean",
            background: .gradient(Color(hex: "#0F2027"), Color(hex: "#203A43"), angle: 135),
            accentColor: Color(hex: "#00D4FF")
        ),
        FlinkPreset(
            name: "Aurora",
            background: .mesh([Color(hex: "#4facfe"), Color(hex: "#00f2fe"), Color(hex: "#43e97b")]),
            accentColor: Color(hex: "#FFFFFF")
        ),
        FlinkPreset(
            name: "Golden",
            background: .gradient(Color(hex: "#f7971e"), Color(hex: "#ffd200"), angle: 120),
            accentColor: Color(hex: "#2D1B00")
        ),
        FlinkPreset(
            name: "Midnight",
            background: .gradient(Color(hex: "#1a1a2e"), Color(hex: "#16213e"), angle: 160),
            accentColor: Color(hex: "#E5007D")
        ),
        FlinkPreset(
            name: "Snow",
            background: .solidColor(Color(hex: "#F8F9FA")),
            accentColor: Color(hex: "#1A1A6C")
        ),
    ]
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
