// records the movie for the readme, on a mac nobody sits at
import AppKit

setbuf(stdout, nil)
let out = CommandLine.arguments[1]
try? FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)
let screen = NSScreen.main!
print("screen:", screen.frame, "scale:", screen.backingScaleFactor)

let color = NSImage(size: .init(width: 64, height: 64), flipped: false) { rect in
  NSColor(srgbRed: 0.45, green: 0.56, blue: 0.62, alpha: 1).setFill()
  rect.fill()
  return true
}
let wallpaper = URL(fileURLWithPath: "/tmp/wallpaper.png")
try NSBitmapImageRep(data: color.tiffRepresentation!)!.representation(using: .png, properties: [:])!.write(to: wallpaper)
for screen in NSScreen.screens { try NSWorkspace.shared.setDesktopImageURL(wallpaper, for: screen) }
run("/bin/sh", "-c", """
defaults write com.apple.dock autohide -bool true; killall Dock
defaults write com.apple.TextEdit NSFixedPitchFontSize -int 14
defaults write com.apple.TextEdit NSQuitAlwaysKeepsWindows -bool false
defaults write io.github.cole-godfrey.whatis opened -bool true
""")
print(run("/usr/bin/open", "/Applications/Whatis.app"))
wait(3)

let area = edit("""
02:10:41 worker 7 started, pid 4711
02:10:41 loaded the schedule "*/15 9-17 * * 1-5"
02:10:42 the token expires at 1767225600
02:10:44 wrote /etc/app/secrets.env, mode 0640
02:11:05 request failed: NSURLErrorDomain Code=-1009
02:11:06 container exited with exit code 137
02:11:06 last crash: 0x8badf00d
""", named: "worker.log")
let editor = app("com.apple.TextEdit")!, window = (attribute(editor, "AXWindows") as! [AXUIElement])[0]
var at = CGPoint(x: 80, y: 80), size = CGSize(width: 560, height: 330)
AXUIElementSetAttributeValue(window, "AXPosition" as CFString, AXValueCreate(.cgPoint, &at)!)
AXUIElementSetAttributeValue(window, "AXSize" as CFString, AXValueCreate(.cgSize, &size)!)
wait(1)
move(.init(x: 460, y: 360))
let part = "40,50,640,400"
let recorder = Process()
recorder.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
recorder.arguments = ["-v", "-R", part, out + "/movie.mov"]
try recorder.run()
wait(3)
let started = Date()
for value in ["1767225600", "*/15 9-17 * * 1-5", "exit code 137", "0x8badf00d", "-1009"] {
  let rect = place(of: value, in: area)
  let start = CGPoint(x: rect.minX + 1, y: rect.midY), end = CGPoint(x: rect.maxX - 1, y: rect.midY)
  glide(start)
  button(.leftMouseDown, start)
  glide(end, 0.5, dragging: true)
  button(.leftMouseUp, end)
  wait(0.25)
  print(Date().timeIntervalSince(started), value, "selected:", attribute(area, "AXSelectedText") as? String ?? "-")
  press(14, [.maskCommand, .maskShift])
  wait(0.8)
  run("/usr/sbin/screencapture", "-x", "-C", "-R", part, out + "/" + value.filter(\.isNumber) + ".png")
  wait(1.6)
  press(53)
  wait(0.3)
}
glide(.init(x: 460, y: 360))
wait(0.5)
recorder.interrupt()
recorder.waitUntilExit()
print(run("/bin/ls", "-la", out))
