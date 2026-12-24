// uses the real app like a person would: selects text in textedit, presses the keys and takes pictures.
// it moves the pointer and types, so only run it on a mac nobody sits at: swift support/demo.swift folder
import AppKit

setbuf(stdout, nil)
let folder = URL(fileURLWithPath: CommandLine.arguments[1])
try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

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

func picture(_ name: String) {
  run("/usr/sbin/screencapture", "-x", "-C", folder.appendingPathComponent(name + ".png").path)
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

print("trusted:", AXIsProcessTrusted(), "screen:", NSScreen.main?.frame ?? .zero, "scale:", NSScreen.main?.backingScaleFactor ?? 0, "macos:", ProcessInfo.processInfo.operatingSystemVersionString)
picture("0-before")
print("opening the app:", run("/usr/bin/open", "/Applications/Whatis.app"))
wait(4)
picture("1-first-start")
print("first start shows:", shown())
if app("io.github.cole-godfrey.whatis") == nil {
  wait(5)
  print(run("/bin/sh", "-c", "for f in ~/Library/Logs/DiagnosticReports/Whatis*; do echo $f; tail -n +2 $f | plutil -extract exception xml1 -o - - | grep string; tail -n +2 $f | plutil -extract asi xml1 -o - - | grep string; tail -n +2 $f | grep -o '\"symbol\":\"[^\"]*\"' | head -30; done"))
  exit(1)
}
press(53) // esc
wait(1)
print("after esc:", shown())

let log = """
2026-01-01T00:00:03Z worker started, pid 4711
token expires at 1767225600
schedule "*/15 9-17 * * 1-5" loaded
container exited with exit code 137
app was stopped with 0x8badf00d
request failed: NSURLErrorDomain Code=-1009
chmod 0640 /etc/app/secrets.env
"""
let file = "/tmp/worker.txt"
try log.write(toFile: file, atomically: true, encoding: .utf8)
print("textedit:", run("/usr/bin/open", "-a", "TextEdit", file))
wait(4)
NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.TextEdit").first?.activate()
wait(1)
picture("2-textedit")
var found: AXUIElement?
for _ in 1...30 where found == nil {
  found = (app("com.apple.TextEdit").flatMap { attribute($0, "AXWindows") as? [AXUIElement] } ?? []).compactMap { area($0) }.first
  if found == nil { wait(1) }
}
guard let area = found else { print("no window of textedit"); exit(1) }
for (n, (first, all)) in [("1767225600", "1767225600"), ("0x8badf00d", "0x8badf00d"), ("137", "137")].enumerated() {
  let rect = place(of: first, in: area)
  print(all, "is at", rect)
  click(.init(x: rect.midX, y: rect.midY), times: 2)
  print("selected:", attribute(area, "AXSelectedText") as? String ?? "-")
  press(14, [.maskCommand, .maskShift]) // e
  wait(1.5)
  picture("3-\(n)")
  print("shows:", shown())
  if n == 0, let row = place(of: "thu 2026-01-01") {
    print("clicking on the row at", row)
    click(.init(x: row.midX, y: row.midY))
    print("copied:", NSPasteboard.general.string(forType: .string) ?? "-", "still open:", !shown().isEmpty)
    picture("3-copied")
    wait(1.2)
  }
  press(53)
  wait(0.6)
  print("after esc:", shown(), "in front:", NSWorkspace.shared.frontmostApplication?.localizedName ?? "-")
}
press(13, [.maskControl, .maskAlternate]) // w
wait(1.5)
picture("4-field")
print("field:", shown(), "in front:", NSWorkspace.shared.frontmostApplication?.localizedName ?? "-")
func box(_ element: AXUIElement) -> AXUIElement? {
  if attribute(element, "AXRole") as? String == "AXCheckBox" { return element }
  for child in children(element) { if let found = box(child) { return found } }
  return nil
}
if let app = app("io.github.cole-godfrey.whatis"), let window = (attribute(app, "AXWindows") as? [AXUIElement])?.compactMap({ box($0) }).first {
  for _ in 1...2 {
    AXUIElementPerformAction(window, "AXPress" as CFString)
    wait(2)
    print("open at login:", attribute(window, "AXValue") ?? "-" as AnyObject, run("/bin/sh", "-c", "sudo sfltool dumpbtm | grep -i -B3 -A9 'Name: *Whatis' | grep -i 'name:\\|disposition\\|url' | head -8"))
    picture("4-login-\(attribute(window, "AXValue") ?? 9 as AnyObject)")
  }
} else { print("no checkbox") }
for (key, flags) in [(CGKeyCode(29), CGEventFlags()), (7, []), (2, []), (14, []), (0, []), (2, [])] { press(key, flags) } // 0xdead
wait(0.8)
picture("5-typed")
print("typed 0xdead:", shown())
press(53)
wait(1)
print("after esc:", shown(), "in front:", NSWorkspace.shared.frontmostApplication?.localizedName ?? "-")

let screen = CGDisplayBounds(CGMainDisplayID())
for (name, at) in [("right", CGPoint(x: screen.maxX - 4, y: 300)), ("left", .init(x: 2, y: 300)), ("bottom", .init(x: 500, y: screen.maxY - 3)), ("top", .init(x: 500, y: 60))] {
  move(at)
  press(13, [.maskControl, .maskAlternate])
  wait(1.2)
  picture("6-\(name)")
  press(53)
  wait(0.8)
}
press(13, [.maskControl, .maskAlternate])
wait(1.2)
if let row = place(of: "0x8badf00d") {
  click(.init(x: row.midX, y: row.midY))
  wait(0.5)
  print("clicked on an example:", shown())
}
press(53)
wait(0.8)
move(.init(x: 500, y: 500))
run("/usr/bin/open", "whatis:" + (1...60).map { "line%20\($0)%20exit%20code%20\($0)" }.joined(separator: "%0A"))
wait(1.5)
picture("7-long")
print("in front:", NSWorkspace.shared.frontmostApplication?.localizedName ?? "-", "at", place(of: "exit code 9") ?? .zero, "windows:", (app("io.github.cole-godfrey.whatis").flatMap { attribute($0, "AXWindows") as? [AXUIElement] } ?? []).count)
if let line = place(of: "exit code 9") {
  click(.init(x: line.midX, y: line.midY))
  print("after a click inside:", shown().count)
}
click(.init(x: 300, y: 620))
wait(1)
print("after a click somewhere else:", shown().count)
