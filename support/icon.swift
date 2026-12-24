// draws the icon: swift support/icon.swift, which writes support/Whatis.icns
import AppKit

let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
let set = FileManager.default.temporaryDirectory.appendingPathComponent("Whatis.iconset")
try? FileManager.default.removeItem(at: set)
try FileManager.default.createDirectory(at: set, withIntermediateDirectories: true)

func draw(_ size: Int) -> Data {
  let image = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: image)
  let context = NSGraphicsContext.current!.cgContext
  context.scaleBy(x: CGFloat(size) / 1024, y: CGFloat(size) / 1024)

  // apple's grid for icons: 824 of 1024 points
  NSColor(srgbRed: 0.063, green: 0.071, blue: 0.09, alpha: 1).setFill()
  NSBezierPath(roundedRect: .init(x: 100, y: 100, width: 824, height: 824), xRadius: 186, yRadius: 186).fill()

  context.translateBy(x: 196, y: 372)
  context.scaleBy(x: 19.4, y: 19.4)
  func pen(_ color: NSColor, _ width: CGFloat, _ path: NSBezierPath) {
    color.setStroke()
    path.lineWidth = width
    path.lineCapStyle = .round
    path.lineJoinStyle = .round
    path.stroke()
  }
  let white = NSColor(srgbRed: 0.93, green: 0.94, blue: 0.96, alpha: 1), blue = NSColor(srgbRed: 0.35, green: 0.62, blue: 1, alpha: 1)
  pen(white, 2.1, NSBezierPath(roundedRect: .init(x: 1.5, y: 1.5, width: 7.4, height: 11.6), xRadius: 3.7, yRadius: 3.7))
  let x = NSBezierPath()
  x.move(to: .init(x: 13, y: 1.5)); x.line(to: .init(x: 20, y: 9.2))
  x.move(to: .init(x: 13, y: 9.2)); x.line(to: .init(x: 20, y: 1.5))
  pen(white, 2.1, x)
  let hook = NSBezierPath()
  hook.appendArc(withCenter: .init(x: 27.8, y: 9.7), radius: 3.4, startAngle: 170, endAngle: -55, clockwise: true)
  hook.curve(to: .init(x: 27.8, y: 4.7), controlPoint1: .init(x: 28.4, y: 6.3), controlPoint2: .init(x: 27.8, y: 5.8))
  pen(blue, 2.1, hook)
  let dot = NSBezierPath()
  dot.move(to: .init(x: 27.8, y: 1.5)); dot.line(to: .init(x: 27.8, y: 1.52))
  pen(blue, 2.5, dot)
  return image.representation(using: .png, properties: [:])!
}

for size in [16, 32, 128, 256, 512] {
  try draw(size).write(to: set.appendingPathComponent("icon_\(size)x\(size).png"))
  try draw(size * 2).write(to: set.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
}
let tool = Process()
tool.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
tool.arguments = ["-c", "icns", set.path, "-o", folder.appendingPathComponent("Whatis.icns").path]
try tool.run()
tool.waitUntilExit()
