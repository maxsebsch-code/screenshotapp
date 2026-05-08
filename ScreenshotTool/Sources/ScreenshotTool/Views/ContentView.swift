import SwiftUI
import UniformTypeIdentifiers

// MARK: - Main Content View

struct ContentView: View {
    @StateObject private var canvasState = CanvasState()
    @State private var loadedImage: NSImage?
    @State private var exportSettings = ExportSettings()
    @State private var selectedPreset = FlinkPalette.presets[0]
    @State private var showingExporter = false
    @State private var showingSidePanel = true
    @State private var isHoveringDropZone = false
    @State private var showingCaptureMenu = false

    var body: some View {
        HSplitView {
            // Left Panel — presets and settings
            if showingSidePanel {
                sidePanel
                    .frame(minWidth: 260, maxWidth: 320)
            }

            // Main canvas area
            VStack(spacing: 0) {
                // Toolbar
                AnnotationToolbar(state: canvasState)
                    .padding(.top, 8)

                Divider()

                // Canvas / drop zone
                canvasArea
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                Divider()

                // Bottom bar
                bottomBar
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Button {
                    withAnimation { showingSidePanel.toggle() }
                } label: {
                    Image(systemName: showingSidePanel ? "sidebar.left" : "sidebar.left")
                }
                .help(showingSidePanel ? "Hide Panel" : "Show Panel")
            }

            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    captureScreen()
                } label: {
                    Label("Capture", systemImage: "camera.viewfinder")
                }
                .help("Take screenshot (⌘⇧3)")
                .keyboardShortcut("3", modifiers: [.command, .shift])

                Button {
                    openImagePicker()
                } label: {
                    Label("Open", systemImage: "photo.badge.plus")
                }
                .help("Open image file (⌘O)")
                .keyboardShortcut("o", modifiers: .command)

                if loadedImage != nil {
                    Button {
                        exportImage()
                    } label: {
                        Label("Export", systemImage: "square.and.arrow.up")
                    }
                    .help("Export image (⌘E)")
                    .keyboardShortcut("e", modifiers: .command)
                    .buttonStyle(.borderedProminent)
                }
            }
        }
    }

    // MARK: - Side Panel

    private var sidePanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // App header
                HStack {
                    Image(systemName: "camera.aperture")
                        .font(.title2)
                        .foregroundStyle(Color.accentColor)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Screenshot")
                            .font(.headline)
                        Text("Flink Annotator")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)

                Divider()
                    .padding(.horizontal, 8)

                PresetPicker(selectedPreset: $selectedPreset, exportSettings: $exportSettings)
                    .padding(.horizontal, 8)

                Spacer()
            }
        }
        .background(.windowBackground)
    }

    // MARK: - Canvas Area

    private var canvasArea: some View {
        Group {
            if let image = loadedImage {
                ZStack {
                    // Checkerboard background outside the preset area
                    CheckerboardPattern()
                        .opacity(0.15)

                    ExportPreview(
                        image: image,
                        settings: exportSettings,
                        canvasState: canvasState,
                        displayScale: 1.0
                    )
                    .padding(24)
                }
            } else {
                DropZone(isHovering: $isHoveringDropZone) {
                    openImagePicker()
                }
                .onDrop(of: [.image, .fileURL], isTargeted: $isHoveringDropZone) { providers in
                    handleDrop(providers: providers)
                }
            }
        }
        .onDrop(of: [.image, .fileURL], isTargeted: .constant(false)) { providers in
            handleDrop(providers: providers)
        }
    }

    // MARK: - Bottom Bar

    private var bottomBar: some View {
        HStack {
            if let image = loadedImage {
                Text("\(Int(image.size.width)) × \(Int(image.size.height))")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)

                Spacer()

                Text("\(canvasState.annotations.count) annotation\(canvasState.annotations.count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Button("Clear Canvas") {
                    canvasState.pushUndo()
                    canvasState.annotations = []
                }
                .font(.caption)
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)

                Button("Change Image") {
                    openImagePicker()
                }
                .font(.caption)
                .buttonStyle(.plain)
            } else {
                Spacer()
                Text("Drop an image or use ⌘O to open")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    // MARK: - Actions

    private func captureScreen() {
        // Minimize window, capture, then restore
        NSApp.mainWindow?.miniaturize(nil)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            let task = Process()
            task.launchPath = "/usr/sbin/screencapture"
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("flink_capture_\(Date().timeIntervalSince1970).png")
            task.arguments = ["-i", tempURL.path]
            task.terminationHandler = { _ in
                DispatchQueue.main.async {
                    NSApp.mainWindow?.deminiaturize(nil)
                    if let image = NSImage(contentsOf: tempURL) {
                        loadedImage = image
                        canvasState.annotations = []
                    }
                }
            }
            try? task.run()
        }
    }

    private func openImagePicker() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.png, .jpeg, .tiff, .bmp, .gif, .heic]
        panel.allowsMultipleSelection = false
        panel.canChooseFiles = true
        panel.canChooseDirectories = false

        if panel.runModal() == .OK, let url = panel.url,
           let image = NSImage(contentsOf: url) {
            loadedImage = image
            canvasState.annotations = []
        }
    }

    private func exportImage() {
        guard let image = loadedImage else { return }

        let panel = NSSavePanel()
        panel.allowedContentTypes = [.png]
        panel.nameFieldStringValue = "screenshot-\(Int(Date().timeIntervalSince1970)).png"

        if panel.runModal() == .OK, let url = panel.url {
            renderAndSave(image: image, to: url)
        }
    }

    private func renderAndSave(image: NSImage, to url: URL) {
        let imgSize = image.size
        let padding = exportSettings.useBackground ? exportSettings.padding : 0
        let insetScale = exportSettings.useInset ? exportSettings.insetScale : 1.0
        let scaledW = imgSize.width * insetScale
        let scaledH = imgSize.height * insetScale
        let totalW = scaledW + padding * 2
        let totalH = scaledH + padding * 2

        let offscreen = NSImage(size: CGSize(width: totalW, height: totalH))
        offscreen.lockFocus()
        defer { offscreen.unlockFocus() }

        let ctx = NSGraphicsContext.current!.cgContext

        // Background
        if exportSettings.useBackground {
            let hostingView = NSHostingView(rootView:
                exportSettings.preset.background.view()
                    .frame(width: totalW, height: totalH)
            )
            hostingView.frame = CGRect(origin: .zero, size: CGSize(width: totalW, height: totalH))
            hostingView.layer?.render(in: ctx)
        }

        // Screenshot with shadow
        let imgRect = CGRect(
            x: padding,
            y: padding,
            width: scaledW,
            height: scaledH
        )

        ctx.saveGState()
        // Shadow
        let shadowColor = CGColor(red: 0, green: 0, blue: 0, alpha: CGFloat(exportSettings.shadowOpacity))
        ctx.setShadow(offset: CGSize(width: 0, height: -exportSettings.shadowRadius * 0.3),
                      blur: exportSettings.shadowRadius,
                      color: shadowColor)

        // Clip to rounded rect
        let path = CGPath(roundedRect: imgRect,
                          cornerWidth: exportSettings.cornerRadius,
                          cornerHeight: exportSettings.cornerRadius,
                          transform: nil)
        ctx.addPath(path)
        ctx.clip()
        ctx.setShadow(offset: .zero, blur: 0, color: nil)

        // Draw image
        image.draw(in: imgRect)
        ctx.restoreGState()

        // Save as PNG
        if let tiffData = offscreen.tiffRepresentation,
           let bitmap = NSBitmapImageRep(data: tiffData),
           let pngData = bitmap.representation(using: .png, properties: [:]) {
            try? pngData.write(to: url)

            NSWorkspace.shared.activateFileViewerSelecting([url])
        }
    }

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
                provider.loadObject(ofClass: NSImage.self) { obj, _ in
                    if let img = obj as? NSImage {
                        DispatchQueue.main.async {
                            self.loadedImage = img
                            self.canvasState.annotations = []
                        }
                    }
                }
                return true
            }
            if provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
                provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier) { item, _ in
                    if let data = item as? Data,
                       let url = URL(dataRepresentation: data, relativeTo: nil),
                       let img = NSImage(contentsOf: url) {
                        DispatchQueue.main.async {
                            self.loadedImage = img
                            self.canvasState.annotations = []
                        }
                    }
                }
                return true
            }
        }
        return false
    }
}

// MARK: - Drop Zone

struct DropZone: View {
    @Binding var isHovering: Bool
    let onTap: () -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(
                    style: StrokeStyle(lineWidth: 2, dash: [8, 5])
                )
                .foregroundStyle(isHovering ? Color.accentColor : Color.secondary.opacity(0.4))
                .frame(width: 440, height: 280)
                .animation(.easeInOut(duration: 0.2), value: isHovering)

            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(isHovering ? Color.accentColor.opacity(0.1) : Color.secondary.opacity(0.06))
                        .frame(width: 80, height: 80)
                        .animation(.easeInOut(duration: 0.2), value: isHovering)

                    Image(systemName: isHovering ? "photo.badge.checkmark" : "photo.badge.plus")
                        .font(.system(size: 32))
                        .foregroundStyle(isHovering ? Color.accentColor : Color.secondary)
                        .animation(.spring(response: 0.3), value: isHovering)
                }

                VStack(spacing: 6) {
                    Text("Drop a screenshot here")
                        .font(.title3.weight(.medium))
                        .foregroundStyle(isHovering ? .primary : .secondary)

                    Text("or click to open from file")
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                }

                HStack(spacing: 20) {
                    ShortcutBadge(key: "⌘O", label: "Open")
                    ShortcutBadge(key: "⌘⇧3", label: "Capture")
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { onTap() }
    }
}

struct ShortcutBadge: View {
    let key: String
    let label: String

    var body: some View {
        HStack(spacing: 5) {
            Text(key)
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 5))
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Checkerboard Pattern

struct CheckerboardPattern: View {
    var body: some View {
        Canvas { ctx, size in
            let tileSize: CGFloat = 20
            var row = 0
            var y: CGFloat = 0
            while y < size.height {
                var col = 0
                var x: CGFloat = 0
                while x < size.width {
                    let isLight = (row + col) % 2 == 0
                    ctx.fill(
                        Path(CGRect(x: x, y: y, width: tileSize, height: tileSize)),
                        with: .color(isLight ? .gray.opacity(0.3) : .gray.opacity(0.1))
                    )
                    x += tileSize
                    col += 1
                }
                y += tileSize
                row += 1
            }
        }
    }
}
