import AppKit
import ApplicationServices

/// Holds the destination and selection for the duration of the provider request.
@MainActor final class SelectedText {
    struct Snapshot {
        let target: TextInsertion.Target
        let text: String
        let range: CFRange?
        let fieldValue: String?
        var supportsAccessibilityVerification: Bool { range != nil }
        func matches(_ other: Snapshot?) -> Bool {
            guard let other else { return false }
            guard target.matches(other.target), text == other.text, fieldValue == other.fieldValue else { return false }
            switch (range, other.range) {
            case let (lhs?, rhs?):
                return lhs.location == rhs.location && lhs.length == rhs.length
            case (nil, nil):
                return true
            default:
                return false
            }
        }
    }
    private let read: @MainActor () -> Snapshot?
    private let confirmed: @MainActor (Snapshot, String) -> Bool
    private let insertion: TextInsertion
    private let currentTarget: @MainActor () -> TextInsertion.Target?
    private let isTrusted: @MainActor () -> Bool
    private let postEvent: @MainActor (CGEvent) -> Void
    private let pasteboard: NSPasteboard
    private let copyPollAttempts: Int
    private let waitForCopyPoll: @MainActor () async throws -> Void
    private let waitForVerification: @MainActor () async throws -> Void
    init(read: @escaping @MainActor () -> Snapshot? = SelectedText.focusedSelection,
         confirmed: @escaping @MainActor (Snapshot, String) -> Bool = SelectedText.replacementConfirmed,
         insertion: TextInsertion = TextInsertion(),
         currentTarget: @escaping @MainActor () -> TextInsertion.Target? = TextInsertion.focusedTarget,
         isTrusted: @escaping @MainActor () -> Bool = { AXIsProcessTrusted() },
         postEvent: @escaping @MainActor (CGEvent) -> Void = { $0.post(tap: .cghidEventTap) },
         pasteboard: NSPasteboard = .general,
         copyPollAttempts: Int = 16,
         waitForCopyPoll: @escaping @MainActor () async throws -> Void = { try await Task.sleep(for: .milliseconds(15)) },
         waitForVerification: @escaping @MainActor () async throws -> Void = { try await Task.sleep(for: .milliseconds(100)) }) {
        self.read = read; self.confirmed = confirmed; self.insertion = insertion
        self.currentTarget = currentTarget; self.isTrusted = isTrusted; self.postEvent = postEvent
        self.pasteboard = pasteboard; self.copyPollAttempts = copyPollAttempts
        self.waitForCopyPoll = waitForCopyPoll; self.waitForVerification = waitForVerification
    }
    func capture() async throws -> Snapshot? {
        if let snapshot = read() { return snapshot }
        return try await captureViaCopy()
    }
    func replace(_ text: String, selection: Snapshot, mode: InsertionMode = .paste) async throws -> String? {
        try Task.checkCancellation()
        // Copy-only follows the same setting and never modifies the selected text.
        if mode == .copy { return try await insertion.insert(text, mode: mode) }
        if selection.supportsAccessibilityVerification {
            guard selection.matches(read()) else { return "selectionChanged" }
        } else {
            guard selection.target.matches(currentTarget()) else { return "selectionChanged" }
        }
        if text == selection.text { return nil }
        // Use exactly the same paste/typing path as voice input. AXSelectedText
        // writes can report success in web editors without updating their DOM.
        if let warning = try await insertion.insert(text, mode: mode, expectedTarget: selection.target) { return warning }
        guard selection.supportsAccessibilityVerification else { return nil }
        try await waitForVerification()
        try Task.checkCancellation()
        return confirmed(selection, text) ? nil : "insertionFailed"
    }
    private func captureViaCopy() async throws -> Snapshot? {
        try Task.checkCancellation()
        guard isTrusted(), let target = currentTarget(),
              target.pid != ProcessInfo.processInfo.processIdentifier else { return nil }
        // Snapshot the clipboard before sending Cmd+C. If any format cannot be
        // preserved safely, abort rather than risk losing the user's clipboard.
        guard let backup = TemporaryClipboard(preserving: pasteboard) else { return nil }
        defer { backup.restore() }
        let source = CGEventSource(stateID: .privateState)
        guard let down = CGEvent(keyboardEventSource: source, virtualKey: 8, keyDown: true),
              let up = CGEvent(keyboardEventSource: source, virtualKey: 8, keyDown: false) else { return nil }
        down.flags = .maskCommand; up.flags = .maskCommand
        postEvent(down); postEvent(up)
        for attempt in 0...copyPollAttempts {
            try Task.checkCancellation()
            if pasteboard.changeCount != backup.originalChangeCount {
                let copiedChangeCount = pasteboard.changeCount
                let copied = pasteboard.string(forType: .string)
                backup.restore(ifChangeCountEquals: copiedChangeCount)
                guard let text = copied, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                    return nil
                }
                return Snapshot(target: target, text: text, range: nil, fieldValue: nil)
            }
            if attempt < copyPollAttempts { try await waitForCopyPoll() }
        }
        return nil
    }
    private static func focusedSelection() -> Snapshot? {
        guard AXIsProcessTrusted(), let app = NSWorkspace.shared.frontmostApplication,
              app.processIdentifier != ProcessInfo.processInfo.processIdentifier else { return nil }
        let application = AXUIElementCreateApplication(app.processIdentifier)
        if let snapshot = readSelection(from: application, pid: app.processIdentifier) { return snapshot }
        // Chromium/Electron apps (such as Feishu) keep their renderer AX tree off
        // until an assistive client enables AXManualAccessibility.
        if AXUIElementSetAttributeValue(application, "AXManualAccessibility" as CFString, kCFBooleanTrue) == .success {
            return readSelection(from: application, pid: app.processIdentifier)
        }
        return nil
    }
    private static func readSelection(from application: AXUIElement, pid: pid_t) -> Snapshot? {
        var focused: CFTypeRef?
        guard AXUIElementCopyAttributeValue(application, kAXFocusedUIElementAttribute as CFString, &focused) == .success,
              let focused, CFGetTypeID(focused) == AXUIElementGetTypeID() else { return nil }
        let element = focused as! AXUIElement
        var selected: CFTypeRef?, rangeValue: CFTypeRef?, value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXSelectedTextAttribute as CFString, &selected) == .success,
              let text = selected as? String, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        if AXUIElementCopyAttributeValue(element, kAXSelectedTextRangeAttribute as CFString, &rangeValue) == .success,
           let rangeValue, CFGetTypeID(rangeValue) == AXValueGetTypeID() {
            var range = CFRange()
            if AXValueGetValue(rangeValue as! AXValue, .cfRange, &range), range.length > 0 {
                _ = AXUIElementCopyAttributeValue(element, kAXValueAttribute as CFString, &value)
                return Snapshot(target: .init(pid: pid, element: element), text: text, range: range, fieldValue: value as? String)
            }
        }
        return Snapshot(target: .init(pid: pid, element: element), text: text, range: nil, fieldValue: nil)
    }
    private static func replacementConfirmed(_ selection: Snapshot, _ text: String) -> Bool {
        guard let selectedRange = selection.range,
              selection.target.matches(TextInsertion.focusedTarget()),
              let element = selection.target.element else { return false }
        var value: CFTypeRef?
        _ = AXUIElementCopyAttributeValue(element, kAXValueAttribute as CFString, &value)
        if let before = selection.fieldValue, let after = value as? String {
            let range = NSRange(location: selectedRange.location, length: selectedRange.length)
            let source = before as NSString
            guard range.location >= 0, range.length >= 0, range.location <= source.length,
                  range.length <= source.length - range.location else { return false }
            return after == source.replacingCharacters(in: range, with: text)
        }
        // Some contenteditable fields expose only their selection, not AXValue.
        // Confirm the caret moved to the end of the replacement in the same field.
        var rangeValue: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, kAXSelectedTextRangeAttribute as CFString, &rangeValue) == .success,
              let rangeValue, CFGetTypeID(rangeValue) == AXValueGetTypeID() else { return false }
        var range = CFRange()
        guard AXValueGetValue(rangeValue as! AXValue, .cfRange, &range) else { return false }
        return range.length == 0 && range.location == selectedRange.location + text.utf16.count
    }
}
