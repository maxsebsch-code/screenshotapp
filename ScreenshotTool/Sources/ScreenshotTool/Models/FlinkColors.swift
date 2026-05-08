import SwiftUI

// Flink Color Presets — a curated palette for screenshot backgrounds and annotations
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
        // Ocean Breeze
        FlinkPreset(
            name: "Ocean Breeze",
            background: .gradient(
                Color(hex: "#0F2027"),
                Color(hex: "#203A43"),
                angle: 135
            ),
            accentColor: Color(hex: "#00D4FF")
        ),
        // Rose Quartz
        FlinkPreset(
            name: "Rose Quartz",
            background: .gradient(
                Color(hex: "#F093FB"),
                Color(hex: "#F5576C"),
                angle: 135
            ),
            accentColor: Color(hex: "#FFFFFF")
        ),
        // Midnight Bloom
        FlinkPreset(
            name: "Midnight Bloom",
            background: .gradient(
                Color(hex: "#1a1a2e"),
                Color(hex: "#16213e"),
                angle: 160
            ),
            accentColor: Color(hex: "#E94560")
        ),
        // Arctic Aurora
        FlinkPreset(
            name: "Arctic Aurora",
            background: .mesh([
                Color(hex: "#4facfe"),
                Color(hex: "#00f2fe"),
                Color(hex: "#43e97b")
            ]),
            accentColor: Color(hex: "#FFFFFF")
        ),
        // Golden Hour
        FlinkPreset(
            name: "Golden Hour",
            background: .gradient(
                Color(hex: "#f7971e"),
                Color(hex: "#ffd200"),
                angle: 120
            ),
            accentColor: Color(hex: "#2D1B00")
        ),
        // Cyber Grape
        FlinkPreset(
            name: "Cyber Grape",
            background: .gradient(
                Color(hex: "#4776E6"),
                Color(hex: "#8E54E9"),
                angle: 135
            ),
            accentColor: Color(hex: "#FFFFFF")
        ),
        // Emerald Mist
        FlinkPreset(
            name: "Emerald Mist",
            background: .gradient(
                Color(hex: "#134E5E"),
                Color(hex: "#71B280"),
                angle: 145
            ),
            accentColor: Color(hex: "#E0FFE8")
        ),
        // Lava Stone
        FlinkPreset(
            name: "Lava Stone",
            background: .gradient(
                Color(hex: "#200122"),
                Color(hex: "#6f0000"),
                angle: 135
            ),
            accentColor: Color(hex: "#FF6B6B")
        ),
        // Snow Cotton
        FlinkPreset(
            name: "Snow Cotton",
            background: .solidColor(Color(hex: "#F8F9FA")),
            accentColor: Color(hex: "#212529")
        ),
        // Ink Wash
        FlinkPreset(
            name: "Ink Wash",
            background: .solidColor(Color(hex: "#1C1C1E")),
            accentColor: Color(hex: "#FFFFFF")
        ),
        // Candy Pop
        FlinkPreset(
            name: "Candy Pop",
            background: .mesh([
                Color(hex: "#FF9A9E"),
                Color(hex: "#FAD0C4"),
                Color(hex: "#FF9A9E")
            ]),
            accentColor: Color(hex: "#6B1D4E")
        ),
        // Deep Space
        FlinkPreset(
            name: "Deep Space",
            background: .mesh([
                Color(hex: "#0d0d0d"),
                Color(hex: "#1a1a3e"),
                Color(hex: "#0d0d0d")
            ]),
            accentColor: Color(hex: "#00FFFF")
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
