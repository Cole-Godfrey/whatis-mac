import AppKit
import SwiftUI

@main
@MainActor
final class App: NSObject, NSApplicationDelegate {
  private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
  private let popup = Popup()

  static func main() {
    let app = NSApplication.shared
    let delegate = App()
    app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
  }

  func applicationDidFinishLaunching(_: Notification) {
    item.button?.image = Glyph.image(height: 11)
    item.button?.toolTip = "whatis"
    item.button?.target = self
    item.button?.action = #selector(click)
    NSApp.servicesProvider = self
    NSUpdateDynamicServices()
    Shortcut.shared.pressed = { [weak self] in self?.field(at: .pointer) }
    Task { _ = await Engine.shared.ask("0") } // loads the answers, so the first real one is quick
    if !UserDefaults.standard.bool(forKey: "opened") {
      UserDefaults.standard.set(true, forKey: "opened")
      Task {
        // the icon isn't in the menu bar yet
        try? await Task.sleep(nanoseconds: 700_000_000)
        field(at: button)
      }
    }
  }

  /// Another click on the app in finder or spotlight opens the field, for menu bars without space for the icon.
  func applicationShouldHandleReopen(_: NSApplication, hasVisibleWindows: Bool) -> Bool {
    field(at: .pointer)
    return false
  }

  /// `open 'whatis:0x5f3759df'` in a terminal or a script.
  func application(_: NSApplication, open urls: [URL]) {
    guard let text = urls.first?.absoluteString.dropFirst("whatis:".count).removingPercentEncoding else { return }
    explain(text)
  }

  /// What the entry in the services menu of every app calls, with the text that's selected there.
  @objc func explain(_ board: NSPasteboard, userData _: String, error _: AutoreleasingUnsafeMutablePointer<NSString>) {
    explain(board.string(forType: .string) ?? "")
  }

  private func explain(_ text: String) {
    Task {
      let reply = await Engine.shared.ask(text)
      popup.show(SelectionView(text: text, reply: reply), at: .pointer, typing: false)
    }
  }

  @objc private func click() {
    popup.isOpen ? popup.close() : field(at: button)
  }

  /// macos leaves the icon out if the menu bar is full, and then there's nothing to point at.
  private var button: Popup.Place {
    guard let button = item.button, button.window?.occlusionState.contains(.visible) == true else { return .pointer }
    return .view(button)
  }

  private func field(at place: Popup.Place) {
    popup.show(FieldView(), at: place, typing: true)
  }
}
