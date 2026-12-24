// uses the real app like a person would: selects text in textedit, presses the keys and takes pictures.
// it moves the pointer and types, so only run it on a mac nobody sits at
import AppKit

setbuf(stdout, nil)
let folder = URL(fileURLWithPath: CommandLine.arguments[1])
try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

func picture(_ name: String) {
  run("/usr/sbin/screencapture", "-x", "-C", folder.appendingPathComponent(name + ".png").path)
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
let area = edit(log, named: "worker.txt")
picture("2-textedit")
for (n, (first, all)) in [("1767225600", "1767225600"), ("0x8badf00d", "0x8badf00d"), ("137", "137")].enumerated() {
  let rect = place(of: first, in: area)
  print(all, "is at", rect)
  click(.init(x: rect.midX, y: rect.midY), times: 2)
  print("selected:", attribute(area, "AXSelectedText") as? String ?? "-")
  press(14, [.maskCommand, .maskShift]) // e
  let pressed = Date()
  for _ in 1...80 where shown().isEmpty { wait(0.1) }
  print("seconds until it's there:", Date().timeIntervalSince(pressed))
  wait(0.7)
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
