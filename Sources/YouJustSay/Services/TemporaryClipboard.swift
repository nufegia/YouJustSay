import AppKit

/// Owns a temporary clipboard replacement or backup without overwriting a later copy.
@MainActor final class TemporaryClipboard {
    private let pasteboard: NSPasteboard
    private let originalItems: [NSPasteboardItem]
    let originalChangeCount: Int
    private let replacementChangeCount: Int?
    private var restored = false

    private static func snapshot(of pasteboard: NSPasteboard) -> (items: [NSPasteboardItem], changeCount: Int)? {
        let changeCount = pasteboard.changeCount
        var items: [NSPasteboardItem] = []
        for source in pasteboard.pasteboardItems ?? [] {
            let item = NSPasteboardItem()
            for type in source.types {
                // Preserve every format, including images and file references.
                // If a promised format cannot be read, leave the clipboard alone.
                guard let data = source.data(forType: type) else { return nil }
                item.setData(data, forType: type)
            }
            items.append(item)
        }
        guard pasteboard.changeCount == changeCount else { return nil }
        return (items, changeCount)
    }

    /// Snapshots the clipboard without modifying it, so a temporary Cmd+C can be
    /// restored cleanly if the target app writes to the pasteboard.
    init?(preserving pasteboard: NSPasteboard) {
        guard let saved = Self.snapshot(of: pasteboard) else { return nil }
        self.pasteboard = pasteboard
        originalItems = saved.items
        originalChangeCount = saved.changeCount
        replacementChangeCount = nil
    }

    init?(text: String, pasteboard: NSPasteboard) {
        guard let saved = Self.snapshot(of: pasteboard) else { return nil }
        self.pasteboard = pasteboard
        originalItems = saved.items
        originalChangeCount = saved.changeCount
        pasteboard.clearContents()
        guard pasteboard.setString(text, forType: .string) else {
            pasteboard.clearContents()
            if !saved.items.isEmpty { pasteboard.writeObjects(saved.items) }
            return nil
        }
        replacementChangeCount = pasteboard.changeCount
    }

    func restore() {
        guard !restored else { return }
        if let replacementChangeCount {
            guard pasteboard.changeCount == replacementChangeCount else { return }
        } else {
            guard pasteboard.changeCount != originalChangeCount else { return }
        }
        writeOriginal()
    }

    func restore(ifChangeCountEquals expected: Int) {
        guard !restored, expected != originalChangeCount, pasteboard.changeCount == expected else { return }
        writeOriginal()
    }

    private func writeOriginal() {
        restored = true
        pasteboard.clearContents()
        if !originalItems.isEmpty { pasteboard.writeObjects(originalItems) }
    }
}
