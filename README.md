# Screenshot Tool — Flink Annotator

A beautiful macOS screenshot annotation tool with **Flink Color Presets** — designed to produce clean, professional screenshots with stunning backgrounds, insets, and annotation overlays.

---

## Features

### Annotation Tools
| Tool | Icon | Description |
|------|------|-------------|
| Select | `cursor.arrow` | Pick and move existing annotations |
| Arrow | `arrow.up.right` | Draw directional arrows with arrowheads |
| Rectangle | `rectangle` | Draw rectangular outlines |
| Circle | `circle` | Draw ellipses / circles |
| Highlight | `highlighter` | Semi-transparent highlight boxes |
| Text | `textformat` | Add floating text labels |
| Pen | `pencil` | Freehand drawing |
| Blur | `drop.halffull` | Redact regions with a blur overlay |
| Number | `number.circle` | Numbered badge callouts (auto-increments) |

### Flink Color Presets
12 handcrafted background themes for beautiful screenshot exports:

| Preset | Style |
|--------|-------|
| Ocean Breeze | Deep blue-teal dark gradient |
| Rose Quartz | Pink-red vibrant gradient |
| Midnight Bloom | Dark navy with deep blue |
| Arctic Aurora | Blue-cyan-green mesh |
| Golden Hour | Warm orange-yellow gradient |
| Cyber Grape | Electric blue-purple gradient |
| Emerald Mist | Forest teal-green gradient |
| Lava Stone | Dark crimson gradient |
| Snow Cotton | Clean white solid |
| Ink Wash | Pure dark solid |
| Candy Pop | Soft pink mesh |
| Deep Space | Ultra-dark space mesh |

### Export Controls
- **Padding** — space between screenshot edge and background (20–160px)
- **Corner Radius** — screenshot corner rounding (0–40px)
- **Shadow** — depth shadow intensity and radius (0–80px)
- **Inset Scale** — shrinks the screenshot within the background (50–98%)
- **Background toggle** — disable to export raw annotated image
- **Inset toggle** — disable for full-bleed layout

### Import Methods
- Drag & drop any image onto the canvas
- `⌘O` — file picker (PNG, JPEG, TIFF, BMP, GIF, HEIC)
- `⌘⇧3` — interactive screen capture via `screencapture -i`

### Keyboard Shortcuts
| Shortcut | Action |
|----------|--------|
| `⌘O` | Open image |
| `⌘E` | Export with background |
| `⌘Z` | Undo |
| `⌘⇧Z` | Redo |
| `⌘⇧3` | Capture screen |
| `Delete` | Remove selected annotation |

---

## Requirements
- macOS 14.0+ (Sonoma)
- Xcode 15+
- Swift 5.9+

## Opening in Xcode

```bash
open ScreenshotTool/ScreenshotTool.xcodeproj
```

Then build and run with `⌘R`.

### Permissions
The app will request:
- **Screen Recording** — for `⌘⇧3` capture
- **Files** — for open/save panels (handled by system)

---

## Project Structure

```
ScreenshotTool/
├── ScreenshotTool.xcodeproj/
│   └── project.pbxproj
└── Sources/ScreenshotTool/
    ├── ScreenshotToolApp.swift       # App entry point
    ├── Models/
    │   ├── FlinkColors.swift         # 12 Flink presets + Color(hex:)
    │   └── AnnotationModels.swift    # Annotation types, CanvasState, ExportSettings
    ├── Views/
    │   ├── ContentView.swift         # Main layout, import/export, drop zone
    │   ├── AnnotationCanvas.swift    # Drawing engine + annotation renderers
    │   ├── PresetPicker.swift        # Flink preset thumbnails + sliders
    │   ├── ToolbarView.swift         # Tool buttons + color palette + stroke width
    │   └── ExportPreview.swift       # Live composited export preview
    └── Assets.xcassets/
```

---

## Architecture

- **`CanvasState`** (`ObservableObject`) — single source of truth for all annotations, active tool, color, and undo/redo stack
- **`ExportSettings`** — value type carrying all background/inset/shadow parameters
- **`FlinkPalette`** — static collection of `FlinkPreset` values, each with a `FlinkBackground` (solid/gradient/mesh) and accent color
- **`AnnotationCanvas`** — renders all annotation types using SwiftUI `Shape`s and handles `DragGesture` to create new ones
- **`ExportPreview`** — composites the screenshot + annotations into the final framed layout, used both for live preview and to drive the `NSImage`-based off-screen render for export
