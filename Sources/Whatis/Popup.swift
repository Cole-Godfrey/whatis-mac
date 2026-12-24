import AppKit
import SwiftUI

/// A popover next to the pointer or under the menu bar item. It goes away with esc or a click somewhere else.
@MainActor
final class Popup: NSObject, NSPopoverDelegate {
  enum Place {
    case pointer
    case view(NSView)
  }

  private let popover = NSPopover()
  private let anchor = NSPanel(contentRect: .init(x: 0, y: 0, width: 2, height: 2), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
  private var clicks: Any?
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

  func show(_ content: some View, at place: Place) {
    popover.animates = false
    popover.close()
    popover.animates = true
    let controller = NSHostingController(rootView: content)
    controller.sizingOptions = .preferredContentSize
    popover.contentViewController = controller
    popover.contentSize = controller.view.fittingSize
    NSApp.activate(ignoringOtherApps: true)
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
    controller.view.window?.makeKey()
    clicks = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]) { [weak self] _ in
      self?.close()
    }
  }

  func close() {
    popover.performClose(nil)
  }

  func popoverDidClose(_: Notification) {
    clicks.map(NSEvent.removeMonitor)
    clicks = nil
    anchor.orderOut(nil)
    guard NSApp.isActive, let before else { return }
    if #available(macOS 14, *) { NSApp.yieldActivation(to: before) }
    before.activate()
  }
}
