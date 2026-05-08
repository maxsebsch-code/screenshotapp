import SwiftUI

// MARK: - Flink Preset Picker

struct PresetPicker: View {
    @Binding var selectedPreset: FlinkPreset
    @Binding var exportSettings: ExportSettings

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Background", systemImage: "photo.artframe")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(FlinkPalette.presets) { preset in
                        PresetThumbnail(preset: preset, isSelected: selectedPreset == preset)
                            .onTapGesture {
                                withAnimation(.spring(response: 0.3)) {
                                    selectedPreset = preset
                                    exportSettings.preset = preset
                                }
                            }
                    }
                }
                .padding(.vertical, 4)
            }

            Divider()

            // Quick toggles
            HStack(spacing: 16) {
                Toggle("Background", isOn: $exportSettings.useBackground)
                    .toggleStyle(.switch)
                    .font(.caption)

                Toggle("Inset", isOn: $exportSettings.useInset)
                    .toggleStyle(.switch)
                    .font(.caption)
            }

            // Sliders
            VStack(spacing: 10) {
                LabeledSlider(label: "Padding", value: $exportSettings.padding, range: 20...160, format: "%.0fpx")
                LabeledSlider(label: "Corner Radius", value: $exportSettings.cornerRadius, range: 0...40, format: "%.0fpx")
                LabeledSlider(label: "Shadow", value: $exportSettings.shadowRadius, range: 0...80, format: "%.0fpx")
                if exportSettings.useInset {
                    LabeledSlider(label: "Inset Scale", value: $exportSettings.insetScale, range: 0.5...0.98, format: "%.0f%%", displayMultiplier: 100)
                }
            }
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Preset Thumbnail

struct PresetThumbnail: View {
    let preset: FlinkPreset
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 5) {
            ZStack {
                preset.background.view()
                    .frame(width: 60, height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                // Mini screenshot mockup
                RoundedRectangle(cornerRadius: 4)
                    .fill(.white.opacity(0.2))
                    .frame(width: 38, height: 24)
                    .shadow(radius: 3)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? preset.accentColor : .clear, lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.2), radius: isSelected ? 6 : 2)
            .scaleEffect(isSelected ? 1.05 : 1.0)

            Text(preset.name)
                .font(.system(size: 9, weight: isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? .primary : .secondary)
                .lineLimit(1)
        }
        .frame(width: 64)
    }
}

// MARK: - Labeled Slider

struct LabeledSlider: View {
    let label: String
    @Binding var value: CGFloat
    let range: ClosedRange<CGFloat>
    let format: String
    var displayMultiplier: Double = 1.0

    var body: some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 90, alignment: .leading)

            Slider(value: $value, in: range)

            Text(String(format: format, Double(value) * displayMultiplier))
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(width: 42, alignment: .trailing)
        }
    }
}
