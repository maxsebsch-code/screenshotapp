import SwiftUI

@main
struct ScreenshotToolApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 900, minHeight: 620)
        }
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: true))
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandGroup(after: .saveItem) {
                Divider()
                Button("Export Image...") {
                    // Handled inside ContentView via keyboard shortcut ⌘E
                }
                .keyboardShortcut("e", modifiers: .command)
            }
        }
    }
}
