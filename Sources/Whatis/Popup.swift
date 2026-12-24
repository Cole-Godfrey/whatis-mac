import AppKit
import Carbon.HIToolbox
import SwiftUI

/// A popover next to the pointer or under the menu bar item. It goes away with a click somewhere else or esc.
@MainActor
final class Popup: NSObject, NSPopoverDelegate {
  enum Place {
    case pointer
    case view(NSView)
  }

  private let popover = NSPopover()
  private let anchor = NSPanel(contentRect: .init(x: 0, y: 0, width: 2, height: 2), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
  private var clicks: Any?
  private var escape: Hotkey?
  private var before = NSWorkspace.shared.frontmostApplication

  var isOpen: Bool { popover.isShown }

  override init() {
    super.init()
    popover.behavior = .applicationDefined
    popover.delegate = self
    anchor.isOpaque = false
    anchor.backgroundColor = .clear
    anchor.ignoresMouseEvents = true
    anchor.level = .popUpMenu
    anchor.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
    // a service brings this app to the front, so this remembers where you were
    NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main) { [weak self] note in
      let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
      MainActor.assumeIsolated {
        if let app, app != .current { self?.before = app }
      }
    }
  }

  func show(_ content: some View, at place: Place, typing: Bool) {
    popover.animates = false
    popover.close()
    popover.animates = true
    popover.contentViewController = Controller(content.environment(\.closePopup, { [weak self] in self?.close() }))
    if typing { NSApp.activate(ignoringOtherApps: true) }
    switch place {
    case .view(let view):
      popover.show(relativeTo: view.bounds, of: view, preferredEdge: .minY)
    case .pointer:
      let at = NSEvent.mouseLocation
      anchor.setFrameOrigin(.init(x: at.x - 1, y: at.y - 1))
      anchor.orderFrontRegardless()
      guard let view = anchor.contentView else { return }
      let above = (NSScreen.screens.first { $0.frame.contains(at) }?.visibleFrame.maxY ?? .infinity) - at.y
      popover.show(relativeTo: view.bounds, of: view, preferredEdge: above > popover.contentSize.height + 20 ? .maxY : .minY)
    }
    popover.contentViewController?.view.window?.makeKey()
    clicks = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]) { [weak self] _ in
      self?.close()
    }
    // the app you came from still has the keyboard, so esc has to be asked for while this is open
    escape = Hotkey(key: kVK_Escape, modifiers: 0) { [weak self] in self?.close() }
  }

  func close() {
    popover.performClose(nil)
  }

  func popoverDidClose(_: Notification) {
    clicks.map(NSEvent.removeMonitor)
    clicks = nil
    escape = nil
    anchor.orderOut(nil)
    guard NSApp.isActive, let before else { return }
    if #available(macOS 14, *) { NSApp.yieldActivation(to: before) }
    before.activate()
  }

  /// Takes the first click right away, so a row can be copied while another app is in front.
  private final class Host<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for _: NSEvent?) -> Bool { true }
  }

  private final class Controller<Content: View>: NSViewController {
    private let content: Content

    init(_ content: Content) {
      self.content = content
      super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable) required init?(coder _: NSCoder) { fatalError() }

    override func loadView() {
      view = Host(rootView: content)
      preferredContentSize = view.fittingSize
    }

    override func viewDidLayout() {
      super.viewDidLayout()
      if preferredContentSize != view.fittingSize { preferredContentSize = view.fittingSize }
    }
  }
}

private struct ClosePopup: EnvironmentKey {
  static let defaultValue: @MainActor () -> Void = {}
}

extension EnvironmentValues {
  var closePopup: @MainActor () -> Void {
    get { self[ClosePopup.self] }
    set { self[ClosePopup.self] = newValue }
  }
}
