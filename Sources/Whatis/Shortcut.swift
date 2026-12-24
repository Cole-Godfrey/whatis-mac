import AppKit
import Carbon.HIToolbox

/// The key that opens the field from every app. It's ctrl + option + w until you pick another one.
@MainActor
final class Shortcut: ObservableObject {
  static let shared = Shortcut()

  @Published private(set) var name = ""
  @Published private(set) var isRecording = false
  var pressed: () -> Void = {}

  private var hotkey: Hotkey?
  private var monitor: Any?
  private let defaults = UserDefaults.standard

  private init() {
    defaults.register(defaults: ["key": kVK_ANSI_W, "modifiers": controlKey | optionKey, "keyName": "⌃⌥W"])
    set(key: defaults.integer(forKey: "key"), modifiers: defaults.integer(forKey: "modifiers"), name: defaults.string(forKey: "keyName") ?? "")
  }

  private func set(key: Int, modifiers: Int, name: String) {
    hotkey = nil
    if !name.isEmpty {
      hotkey = Hotkey(key: key, modifiers: modifiers) { [weak self] in self?.pressed() }
    }
    self.name = hotkey == nil ? "" : name
  }

  func record() {
    guard !isRecording else { return stop() }
    isRecording = true
    hotkey = nil
    monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
      MainActor.assumeIsolated { self?.recorded(event) }
      return nil
    }
  }

  private func recorded(_ event: NSEvent) {
    let flags = event.modifierFlags
    var modifiers = 0, name = ""
    for (flag, carbon, sign) in [(NSEvent.ModifierFlags.control, controlKey, "⌃"), (.option, optionKey, "⌥"), (.shift, shiftKey, "⇧"), (.command, cmdKey, "⌘")] where flags.contains(flag) {
      modifiers |= carbon
      name += sign
    }
    var key = Int(event.keyCode)
    if key == kVK_Escape {
      return stop()
    } else if key == kVK_Delete {
      (key, modifiers, name) = (0, 0, "")
    } else if modifiers & (controlKey | optionKey | cmdKey) == 0 {
      return // a plain letter would be gone in every other app
    } else {
      name += key == kVK_Space ? "space" : (event.charactersIgnoringModifiers ?? "").uppercased()
    }
    defaults.set(key, forKey: "key")
    defaults.set(modifiers, forKey: "modifiers")
    defaults.set(name, forKey: "keyName")
    stop()
  }

  private func stop() {
    monitor.map(NSEvent.removeMonitor)
    monitor = nil
    isRecording = false
    set(key: defaults.integer(forKey: "key"), modifiers: defaults.integer(forKey: "modifiers"), name: defaults.string(forKey: "keyName") ?? "")
  }
}
