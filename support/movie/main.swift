// records the movie for the readme, on a mac nobody sits at
import AppKit

setbuf(stdout, nil)
let out = CommandLine.arguments[1]
try? FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)

// twice the pixels, if the display can do that
let display = CGMainDisplayID()
let modes = CGDisplayCopyAllDisplayModes(display, [kCGDisplayShowDuplicateLowResolutionModes: true] as CFDictionary) as? [CGDisplayMode] ?? []
print(modes.map { "\($0.width)x\($0.height) \($0.pixelWidth)x\($0.pixelHeight)" })
if let sharp = modes.filter({ $0.pixelWidth == 2 * $0.width && $0.width >= 900 }).min(by: { $0.width < $1.width }) {
  print("switching to", sharp.width, sharp.height, CGDisplaySetDisplayMode(display, sharp, nil).rawValue)
  wait(3)
}

let color = NSImage(size: .init(width: 64, height: 64), flipped: false) { rect in
  NSColor(srgbRed: 0.45, green: 0.56, blue: 0.62, alpha: 1).setFill()
  rect.fill()
  return true
}
let wallpaper = URL(fileURLWithPath: "/tmp/wallpaper.png")
try NSBitmapImageRep(data: color.tiffRepresentation!)!.representation(using: .png, properties: [:])!.write(to: wallpaper)
try NSWorkspace.shared.setDesktopImageURL(wallpaper, for: NSScreen.main!)
run("/bin/sh", "-c", "defaults write com.apple.dock autohide -bool true; killall Dock; defaults write com.apple.TextEdit NSFixedPitchFontSize -int 14; defaults write io.github.cole-godfrey.whatis opened -bool true")
print(run("/usr/bin/open", "/Applications/Whatis.app"))
wait(3)
press(53)

let area = edit("""
02:10:41 worker 7 started, pid 4711
02:10:41 loaded the schedule "*/15 9-17 * * 1-5"
02:10:42 the token expires at 1767225600
02:10:44 wrote /etc/app/secrets.env, mode 0640
02:11:05 request failed: NSURLErrorDomain Code=-1009
02:11:06 container exited with exit code 137
02:11:06 last crash: 0x8badf00d
""", named: "worker.log")
if let editor = app("com.apple.TextEdit"), let window = (attribute(editor, "AXWindows") as? [AXUIElement])?.first {
  var at = CGPoint(x: 60, y: 70), size = CGSize(width: 640, height: 400)
  AXUIElementSetAttributeValue(window, "AXPosition" as CFString, AXValueCreate(.cgPoint, &at)!)
  AXUIElementSetAttributeValue(window, "AXSize" as CFString, AXValueCreate(.cgSize, &size)!)
}
wait(1)
move(.init(x: 420, y: 400))
let recorder = Process()
recorder.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
recorder.arguments = ["-v", "-V", "26", "-R", "20,40,720,470", out + "/movie.mov"]
try recorder.run()
wait(2)
for value in ["1767225600", "*/15 9-17 * * 1-5", "137", "-1009", "0x8badf00d"] {
  let rect = place(of: value, in: area)
  let start = CGPoint(x: rect.minX + 1, y: rect.midY), end = CGPoint(x: rect.maxX - 1, y: rect.midY)
  glide(start)
  button(.leftMouseDown, start)
  glide(end, 0.5, dragging: true)
  button(.leftMouseUp, end)
  wait(0.25)
  print(value, "selected:", attribute(area, "AXSelectedText") as? String ?? "-")
  press(14, [.maskCommand, .maskShift])
  wait(0.7)
  run("/usr/sbin/screencapture", "-x", "-C", "-R", "20,40,720,470", out + "/" + value.filter(\.isNumber) + ".png")
  wait(1.6)
  press(53)
  wait(0.3)
}
recorder.waitUntilExit()
print(run("/bin/ls", "-la", out))
