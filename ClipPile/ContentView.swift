import SwiftUI

struct ContentView: View {
    @EnvironmentObject var clipboard: ClipboardMonitor
    @State private var showClearConfirmation = false
    @AppStorage("showMenuBarExtra") private var showMenuBarExtra = true

    private var editorBinding: Binding<String> {
        Binding(
            get: { clipboard.editorText },
            set: { clipboard.editorText = $0 }
        )
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 34, height: 34)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text("ClipPile")
                        .font(.headline)
                    Text(clipboard.isCapturing ? "Capturing copied text" : "Capture paused")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Toggle(isOn: $clipboard.showSeparators) {
                    Label("Separators", systemImage: "line.3.horizontal")
                }
                .toggleStyle(.button)
                .help(clipboard.showSeparators ? "Hide clip separators" : "Show clip separators")

                Toggle(isOn: $showMenuBarExtra) {
                    Label("Menu Bar", systemImage: "menubar.rectangle")
                }
                .toggleStyle(.button)
                .help(showMenuBarExtra ? "Hide the ClipPile menu bar icon" : "Show the ClipPile menu bar icon")

                Button {
                    clipboard.isCapturing.toggle()
                } label: {
                    Label(
                        clipboard.isCapturing ? "Pause" : "Resume",
                        systemImage: clipboard.isCapturing ? "pause.fill" : "play.fill"
                    )
                }

                Button {
                    clipboard.copyAll()
                } label: {
                    Label("Copy All", systemImage: "doc.on.doc")
                }
                .disabled(clipboard.isEmpty)

                Button(role: .destructive) {
                    showClearConfirmation = true
                } label: {
                    Label("Clear", systemImage: "trash")
                }
                .disabled(clipboard.isEmpty)
            }
            .padding(14)

            Divider()

            TextEditor(text: editorBinding)
                .font(.system(size: 15, design: .default))
                .scrollContentBackground(.hidden)
                .padding(12)
                .background(Color(nsColor: .textBackgroundColor))
        }
        .frame(minWidth: 620, idealWidth: 720, minHeight: 520, idealHeight: 760)
        .confirmationDialog(
            "Clear all captured text?",
            isPresented: $showClearConfirmation,
            titleVisibility: .visible
        ) {
            Button("Clear All", role: .destructive) {
                clipboard.clear()
            }
            Button("Cancel", role: .cancel) { }
        }
    }
}
