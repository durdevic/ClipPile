import AppKit
import SwiftUI

@main
struct ClipPileApp: App {
    @StateObject private var clipboard = ClipboardMonitor()
    @AppStorage("showMenuBarExtra") private var showMenuBarExtra = true

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(clipboard)
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(after: .pasteboard) {
                Button("Copy All") {
                    clipboard.copyAll()
                }
                .keyboardShortcut("c", modifiers: [.command, .shift])

                Button(clipboard.showSeparators ? "Hide Separators" : "Show Separators") {
                    clipboard.showSeparators.toggle()
                }
                .keyboardShortcut("s", modifiers: [.command, .shift])

                Button(clipboard.isCapturing ? "Pause Capture" : "Resume Capture") {
                    clipboard.isCapturing.toggle()
                }
                .keyboardShortcut("p", modifiers: [.command, .shift])

                Divider()

                Toggle("Show Menu Bar Icon", isOn: $showMenuBarExtra)
            }
        }

        MenuBarExtra(
            "ClipPile",
            image: "MenuBarIcon",
            isInserted: $showMenuBarExtra
        ) {
                Text(clipboard.isCapturing ? "Capturing copied text" : "Capture paused")

                if clipboard.isEmpty {
                    Text("No clips captured")
                } else {
                    Text("\(clipboard.sections.count) clips captured")
                }

                Divider()

                Button("Copy All") {
                    clipboard.copyAll()
                }
                .disabled(clipboard.isEmpty)

                Button(clipboard.isCapturing ? "Pause Capture" : "Resume Capture") {
                    clipboard.isCapturing.toggle()
                }

                Button(clipboard.showSeparators ? "Hide Separators" : "Show Separators") {
                    clipboard.showSeparators.toggle()
                }

                Divider()

                Button("Hide Menu Bar Icon") {
                    showMenuBarExtra = false
                }

                Button("Open ClipPile") {
                    NSApp.activate(ignoringOtherApps: true)
                    NSApp.windows.first(where: { $0.isVisible })?.makeKeyAndOrderFront(nil)
                }

                Button("Quit ClipPile") {
                    NSApp.terminate(nil)
                }
        }
    }
}
