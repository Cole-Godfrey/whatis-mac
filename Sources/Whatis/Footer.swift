import ServiceManagement
import SwiftUI

/// The settings: the key for the field, and whether the app opens at login.
struct Footer: View {
  @ObservedObject private var shortcut = Shortcut.shared
  @State private var atLogin = SMAppService.mainApp.status == .enabled

  var body: some View {
    HStack(spacing: 12) {
      Button(shortcut.isRecording ? "press a key" : shortcut.name.isEmpty ? "no key" : shortcut.name) { shortcut.record() }
        .help("opens this from any app. click to change it, and backspace turns it off")
      Toggle("open at login", isOn: $atLogin)
        .toggleStyle(.checkbox)
        .onChange(of: atLogin) { on in
          do {
            try on ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister()
          } catch {
            atLogin = SMAppService.mainApp.status == .enabled
          }
        }
      Spacer()
      Button("quit") { NSApp.terminate(nil) }
    }
    .controlSize(.small)
    .font(.system(size: 11))
  }
}
