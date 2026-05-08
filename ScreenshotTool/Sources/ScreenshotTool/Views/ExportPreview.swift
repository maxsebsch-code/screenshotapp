import SwiftUI

// MARK: - Export Preview (the composited result)

struct ExportPreview: View {
    let image: NSImage
    let settings: ExportSettings
    let canvasState: CanvasState
    let displayScale: CGFloat

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if settings.useBackground {
                    settings.preset.background.view()
                }

                composited(in: geo.size)
            }
        }
    }

    @ViewBuilder
    private func composited(in size: CGSize) -> some View {
        let imgSize = image.size
        let availW = size.width - (settings.useBackground ? settings.padding * 2 : 0)
        let availH = size.height - (settings.useBackground ? settings.padding * 2 : 0)
        let scale = min(availW / imgSize.width, availH / imgSize.height)
        let scaledW = imgSize.width * scale * (settings.useInset ? settings.insetScale : 1.0)
        let scaledH = imgSize.height * scale * (settings.useInset ? settings.insetScale : 1.0)

        ZStack {
            Image(nsImage: image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: scaledW, height: scaledH)
                .clipShape(RoundedRectangle(cornerRadius: settings.cornerRadius))
                .shadow(
                    color: .black.opacity(settings.shadowOpacity),
                    radius: settings.shadowRadius,
                    x: 0, y: settings.shadowRadius * 0.3
                )

            // Scale annotation canvas to match screenshot display size
            AnnotationCanvas(state: canvasState, imageSize: CGSize(width: scaledW, height: scaledH))
                .frame(width: scaledW, height: scaledH)
                .clipShape(RoundedRectangle(cornerRadius: settings.cornerRadius))
        }
    }
}

// MARK: - Screenshot Thumbnail for import list

struct ScreenshotThumbnail: View {
    let image: NSImage
    let isSelected: Bool

    var body: some View {
        Image(nsImage: image)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(height: 80)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.2), radius: isSelected ? 6 : 2)
    }
}
