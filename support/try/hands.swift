// what a script needs to use the app like a person would, and to see what it shows
import AppKit

@discardableResult
func run(_ path: String, _ arguments: String...) -> String {
  let process = Process(), pipe = Pipe()
  process.executableURL = URL(fileURLWithPath: path)
  process.arguments = arguments
  process.standardOutput = pipe
  process.standardError = pipe
  try! process.run()
  let data = pipe.fileHandleForReading.readDataToEndOfFile()
  process.waitUntilExit()
  return String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
}

func wait(_ seconds: Double) { RunLoop.current.run(until: Date(timeIntervalSinceNow: seconds)) }

func attribute(_ element: AXUIElement, _ name: String) -> AnyObject? {
  var value: AnyObject?
  AXUIElementCopyAttributeValue(element, name as CFString, &value)
  return value
}

func children(_ element: AXUIElement) -> [AXUIElement] { attribute(element, "AXChildren") as? [AXUIElement] ?? [] }

func app(_ id: String) -> AXUIElement? {
  NSRunningApplication.runningApplications(withBundleIdentifier: id).first.map { AXUIElementCreateApplication($0.processIdentifier) }
}

/// every text in a window of the app, to check what it shows
func texts(_ element: AXUIElement) -> [String] {
  let own = ["AXTitle", "AXValue", "AXDescription"].compactMap { attribute(element, $0) as? String }.filter { !$0.isEmpty }
  return own + children(element).flatMap(texts)
}

/// where the first thing with this text is
func place(of piece: String) -> CGRect? {
  func find(_ element: AXUIElement) -> CGRect? {
    if ["AXTitle", "AXValue", "AXDescription"].contains(where: { (attribute(element, $0) as? String)?.contains(piece) == true }), let at = attribute(element, "AXPosition"), let size = attribute(element, "AXSize") {
      var rect = CGRect.zero
      AXValueGetValue(at as! AXValue, .cgPoint, &rect.origin)
      AXValueGetValue(size as! AXValue, .cgSize, &rect.size)
      return rect
    }
    for child in children(element) { if let found = find(child) { return found } }
    return nil
  }
  guard let app = app("io.github.cole-godfrey.whatis") else { return nil }
  for window in attribute(app, "AXWindows") as? [AXUIElement] ?? [] { if let found = find(window) { return found } }
  return nil
}

func shown() -> [String] {
  guard let app = app("io.github.cole-godfrey.whatis") else { return ["not running"] }
  return (attribute(app, "AXWindows") as? [AXUIElement] ?? []).flatMap(texts)
}

func move(_ to: CGPoint) {
  CGEvent(mouseEventSource: nil, mouseType: .mouseMoved, mouseCursorPosition: to, mouseButton: .left)?.post(tap: .cghidEventTap)
  wait(0.15)
}

func click(_ at: CGPoint, times: Int = 1) {
  move(at)
  for n in 1...times {
    for type in [CGEventType.leftMouseDown, .leftMouseUp] {
      let event = CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: at, mouseButton: .left)
      event?.setIntegerValueField(.mouseEventClickState, value: Int64(n))
      event?.post(tap: .cghidEventTap)
      wait(0.04)
    }
  }
  wait(0.3)
}

func press(_ key: CGKeyCode, _ flags: CGEventFlags = []) {
  for down in [true, false] {
    let event = CGEvent(keyboardEventSource: nil, virtualKey: key, keyDown: down)
    event?.flags = flags
    event?.post(tap: .cghidEventTap)
    wait(0.05)
  }
}

/// moves like a hand does, slow at the start and at the end
func glide(_ to: CGPoint, _ seconds: Double = 0.6, dragging: Bool = false) {
  let from = CGEvent(source: nil)?.location ?? .zero
  let steps = Int(seconds * 60)
  for step in 1...steps {
    let part = Double(step) / Double(steps), eased = part * part * (3 - 2 * part)
    let at = CGPoint(x: from.x + (to.x - from.x) * eased, y: from.y + (to.y - from.y) * eased)
    CGEvent(mouseEventSource: nil, mouseType: dragging ? .leftMouseDragged : .mouseMoved, mouseCursorPosition: at, mouseButton: .left)?.post(tap: .cghidEventTap)
    wait(1.0 / 60)
  }
}

func button(_ type: CGEventType, _ at: CGPoint) {
  CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: at, mouseButton: .left)?.post(tap: .cghidEventTap)
  wait(0.05)
}

/// opens a text file and gives back its text area
func edit(_ text: String, named name: String) -> AXUIElement {
  let file = "/tmp/" + name
  try! text.write(toFile: file, atomically: true, encoding: .utf8)
  run("/usr/bin/open", "-a", "TextEdit", file)
  for _ in 1...30 {
    wait(1)
    guard let editor = app("com.apple.TextEdit"), let window = (attribute(editor, "AXWindows") as? [AXUIElement])?.first, let area = area(window) else { continue }
    NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.TextEdit").first?.activate()
    wait(1)
    return area
  }
  print("no window of textedit")
  exit(1)
}

/// where a piece of text is on the screen, from the text area of textedit
func place(of piece: String, in area: AXUIElement) -> CGRect {
  let text = attribute(area, "AXValue") as? String ?? ""
  let found = (text as NSString).range(of: piece)
  var range = CFRange(location: found.location, length: found.length), rect = CGRect.zero, value: AnyObject?
  AXUIElementCopyParameterizedAttributeValue(area, "AXBoundsForRange" as CFString, AXValueCreate(.cfRange, &range)!, &value)
  if let value { AXValueGetValue(value as! AXValue, .cgRect, &rect) }
  return rect
}

func area(_ element: AXUIElement) -> AXUIElement? {
  if attribute(element, "AXRole") as? String == "AXTextArea" { return element }
  for child in children(element) { if let found = area(child) { return found } }
  return nil
}
