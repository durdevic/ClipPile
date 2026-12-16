import AppKit
import Foundation

final class ClipboardMonitor: ObservableObject {
    @Published private(set) var sections: [String] = [] {
        didSet { save() }
    }
    @Published var isCapturing: Bool = true
    @Published var showSeparators: Bool = true

    private var timer: Timer?
    private var lastChangeCount: Int

    private let sectionsDefaultsKey = "ClipPileSections"
    private let legacyDefaultsKey = "ClipPileCombinedText"

    static let visibleSeparator = "──────────────"

    init() {
        let pasteboard = NSPasteboard.general
        self.lastChangeCount = pasteboard.changeCount

        if let data = UserDefaults.standard.data(forKey: sectionsDefaultsKey),
           let decoded = try? JSONDecoder().decode([String].self, from: data) {
            self.sections = decoded
        } else if let legacyText = UserDefaults.standard.string(forKey: legacyDefaultsKey),
                  !legacyText.isEmpty {
            self.sections = [legacyText]
        }

        timer = Timer.scheduledTimer(withTimeInterval: 0.35, repeats: true) { [weak self] _ in
            self?.checkClipboard()
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    deinit {
        timer?.invalidate()
    }

    var isEmpty: Bool {
        sections.isEmpty || sections.allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    var plainText: String {
        sections.joined(separator: "\n")
    }

    var editorText: String {
        get {
            let separator = showSeparators
                ? "\n\n\(Self.visibleSeparator)\n\n"
                : "\n"
            return sections.joined(separator: separator)
        }
        set {
            if showSeparators {
                let marker = "\n\n\(Self.visibleSeparator)\n\n"
                sections = newValue
                    .components(separatedBy: marker)
                    .filter { !$0.isEmpty }
            } else {
                // In plain mode the document intentionally behaves like one block.
                // Existing sections are restored when simply toggling visibility,
                // but editing the plain view turns the edited result into one section.
                sections = newValue.isEmpty ? [] : [newValue]
            }
        }
    }

    private func checkClipboard() {
        guard isCapturing else { return }

        let pasteboard = NSPasteboard.general
        guard pasteboard.changeCount != lastChangeCount else { return }
        lastChangeCount = pasteboard.changeCount

        // NSPasteboard does not identify which app wrote a value.  Treat a change
        // made while ClipPile is frontmost as an in-app copy, so selecting text in
        // the editor and pressing Command-C never adds a redundant new clip.
        guard !NSApp.isActive else { return }

        guard let copiedText = pasteboard.string(forType: .string) else { return }
        let trimmed = copiedText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        DispatchQueue.main.async { [weak self] in
            self?.sections.append(trimmed)
        }
    }

    func copyAll() {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(plainText, forType: .string)
        lastChangeCount = pasteboard.changeCount
    }

    func clear() {
        sections = []
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(sections) else { return }
        UserDefaults.standard.set(data, forKey: sectionsDefaultsKey)
    }
}
