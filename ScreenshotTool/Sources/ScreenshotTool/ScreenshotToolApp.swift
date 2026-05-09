import SwiftUI
import Carbon.HIToolbox

// MARK: - Notification

extension Notification.Name {
    static let captureScreenshot = Notification.Name("com.flink.captureScreenshot")
}

// MARK: - App Delegate (global ⌘Z hotkey)

class AppDelegate: NSObject, NSApplicationDelegate {
    private var hotKeyRef: EventHotKeyRef?

    func applicationDidFinishLaunching(_ notification: Notification) {
        registerGlobalHotKey()
    }

    private func registerGlobalHotKey() {
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: OSType(kEventHotKeyPressed)
        )

        InstallEventHandler(
            GetApplicationEventTarget(),
            { (_, inEvent, _) -> OSStatus in
                DispatchQueue.main.async {
                    NSApp.unhide(nil)
                    NSApp.activate(ignoringOtherApps: true)
                    NotificationCenter.default.post(name: .captureScreenshot, object: nil)
                }
                return noErr
            },
            1,
            &eventType,
            nil,
            nil
        )

        var hotKeyID = EventHotKeyID(signature: 0x464C4E4B, id: 1) // "FLNK"
        // kVK_ANSI_Z = 6, cmdKey = 256
        RegisterEventHotKey(
            UInt32(kVK_ANSI_Z),
            UInt32(cmdKey),
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
    }
}

// MARK: - App Entry Point

@main
struct ScreenshotToolApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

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
                Button("Export Image...") {}
                    .keyboardShortcut("e", modifiers: .command)
            }
        }
    }
}
