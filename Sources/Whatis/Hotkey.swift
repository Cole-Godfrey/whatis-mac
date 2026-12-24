import AppKit
import Carbon.HIToolbox

/// A key that works in every app, for as long as this object lives. It needs no permission.
@MainActor
final class Hotkey {
  private static var actions: [UInt32: () -> Void] = [:]
  private static var last: UInt32 = 0
  private static let handler: Void = {
    var kind = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
    InstallEventHandler(GetApplicationEventTarget(), { _, event, _ in
      var id = EventHotKeyID()
      GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil, MemoryLayout<EventHotKeyID>.size, nil, &id)
      let number = id.id
      MainActor.assumeIsolated { Hotkey.actions[number]?() }
      return noErr
    }, 1, &kind, nil, nil)
  }()

  private let number: UInt32
  private var key: EventHotKeyRef?

  init?(key code: Int, modifiers: Int, action: @escaping () -> Void) {
    _ = Self.handler
    Self.last += 1
    number = Self.last
    guard RegisterEventHotKey(UInt32(code), UInt32(modifiers), .init(signature: 0x77686174, id: number), GetApplicationEventTarget(), 0, &key) == noErr else { return nil } // 'what'
    Self.actions[number] = action
  }

  deinit {
    let key = key, number = number
    MainActor.assumeIsolated {
      if let key { UnregisterEventHotKey(key) }
      Self.actions[number] = nil
    }
  }
}
