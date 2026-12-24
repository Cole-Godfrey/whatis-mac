import AppKit

/// The sign in the menu bar, 0x? drawn with a pen.
enum Glyph {
  /// 0, x and ? on a field that's 34 wide and 14 high, with y going up
  static func strokes() -> [NSBezierPath] {
    let zero = NSBezierPath(roundedRect: .init(x: 1.5, y: 1.5, width: 7, height: 11), xRadius: 3.5, yRadius: 3.5)
    let x = NSBezierPath()
    x.move(to: .init(x: 13, y: 1.5)); x.line(to: .init(x: 20, y: 9))
    x.move(to: .init(x: 13, y: 9)); x.line(to: .init(x: 20, y: 1.5))
    let hook = NSBezierPath()
    hook.appendArc(withCenter: .init(x: 28, y: 9.3), radius: 3.2, startAngle: 170, endAngle: -60, clockwise: true)
    hook.curve(to: .init(x: 28, y: 4.6), controlPoint1: .init(x: 28.6, y: 6.1), controlPoint2: .init(x: 28, y: 5.6))
    let dot = NSBezierPath()
    dot.move(to: .init(x: 28, y: 1.5)); dot.line(to: .init(x: 28, y: 1.55))
    return [zero, x, hook, dot]
  }

  static func image(height: CGFloat) -> NSImage {
    let scale = height / 14
    let image = NSImage(size: .init(width: 33 * scale, height: height), flipped: false) { _ in
      NSGraphicsContext.current?.cgContext.scaleBy(x: scale, y: scale)
      NSColor.black.setStroke()
      for path in strokes() {
        path.lineWidth = 1.9
        path.lineCapStyle = .round
        path.lineJoinStyle = .round
        path.stroke()
      }
      return true
    }
    image.isTemplate = true
    image.accessibilityDescription = "whatis"
    return image
  }
}
