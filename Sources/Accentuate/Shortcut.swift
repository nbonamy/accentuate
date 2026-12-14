import AppKit
import Carbon.HIToolbox

/// A global keyboard shortcut: a key plus at least one of ⌃ ⌥ ⌘ (⇧ optional).
struct Shortcut: Equatable {
    var keyCode: Int
    var modifiers: CGEventFlags
    /// What the key shows, for display ("F").
    var key: String

    /// ⌃⌥⌘F: ⌥⌘F alone is Find & Replace in many apps.
    static let `default` = Shortcut(keyCode: kVK_ANSI_F, modifiers: [.maskControl, .maskAlternate, .maskCommand], key: "F")
    static let relevantModifiers: CGEventFlags = [.maskControl, .maskAlternate, .maskShift, .maskCommand]

    var display: String {
        var text = ""
        if modifiers.contains(.maskControl) { text += "⌃" }
        if modifiers.contains(.maskAlternate) { text += "⌥" }
        if modifiers.contains(.maskShift) { text += "⇧" }
        if modifiers.contains(.maskCommand) { text += "⌘" }
        return text + key
    }

    func matches(_ event: CGEvent) -> Bool {
        Int(event.getIntegerValueField(.keyboardEventKeycode)) == keyCode
            && event.flags.intersection(Self.relevantModifiers) == modifiers
    }

    /// From a key press in the recorder; nil unless it has ⌃, ⌥ or ⌘ (a bare key would fire while typing).
    init?(event: NSEvent) {
        var flags: CGEventFlags = []
        if event.modifierFlags.contains(.control) { flags.insert(.maskControl) }
        if event.modifierFlags.contains(.option) { flags.insert(.maskAlternate) }
        if event.modifierFlags.contains(.shift) { flags.insert(.maskShift) }
        if event.modifierFlags.contains(.command) { flags.insert(.maskCommand) }
        guard !flags.isDisjoint(with: [.maskControl, .maskAlternate, .maskCommand]) else { return nil }
        let characters = event.charactersIgnoringModifiers?.uppercased() ?? ""
        let names = [kVK_Space: "Space", kVK_Return: "↩", kVK_Tab: "⇥", kVK_Delete: "⌫"]
        let key = names[Int(event.keyCode)] ?? (characters.isEmpty || characters.unicodeScalars.first!.value < 0x20 ? "#\(event.keyCode)" : characters)
        self.init(keyCode: Int(event.keyCode), modifiers: flags, key: key)
    }

    init(keyCode: Int, modifiers: CGEventFlags, key: String) {
        self.keyCode = keyCode
        self.modifiers = modifiers
        self.key = key
    }

    var menuModifiers: NSEvent.ModifierFlags {
        var flags: NSEvent.ModifierFlags = []
        if modifiers.contains(.maskControl) { flags.insert(.control) }
        if modifiers.contains(.maskAlternate) { flags.insert(.option) }
        if modifiers.contains(.maskShift) { flags.insert(.shift) }
        if modifiers.contains(.maskCommand) { flags.insert(.command) }
        return flags
    }

    // Stored as a small dictionary in UserDefaults.
    var plist: [String: Any] { ["keyCode": keyCode, "modifiers": modifiers.rawValue, "key": key] }

    init?(plist: [String: Any]) {
        guard let code = plist["keyCode"] as? Int, let raw = plist["modifiers"] as? UInt64, let key = plist["key"] as? String
        else { return nil }
        self.init(keyCode: code, modifiers: CGEventFlags(rawValue: raw), key: key)
    }
}
