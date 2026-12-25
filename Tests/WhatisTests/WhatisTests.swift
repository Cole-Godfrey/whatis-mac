import SwiftUI
import XCTest
@testable import Whatis

final class WhatisTests: XCTestCase {
  private func first(_ text: String) async -> Answer? {
    await Engine.shared.ask(text).answers?.first
  }

  func testAnswers() async {
    for (text, title, short) in [
      ("0x5f3759df", "well-known number", "the fast inverse square root from quake iii"),
      ("*/15 9-17 * * 1-5", "cron schedule", "every 15 minutes from 09:00 to 17:45, monday to friday"),
      ("0640", "file mode", "rw-r-----"),
      ("exit code 137", "exit code", "stopped by signal 9: sigkill"),
      ("1 KB", "size", "1,000 bytes"),
      ("exit code 146", "exit code", "paused with ctrl+z"),
    ] {
      let answer = await first(text)
      XCTAssertEqual(answer?.title, title, text)
      XCTAssert(answer?.short?.hasPrefix(short) == true, "\(text): \(answer?.short ?? "nothing")")
    }
  }

  func testUnixTime() async {
    let rows = await first("1767225600")?.rows ?? []
    XCTAssert(rows.contains { $0.value == "thu 2026-01-01 00:00:00 UTC" }, "\(rows)")
  }

  func testNothing() async {
    for text in ["", " ", "hello there", "\\"] {
      let reply = await Engine.shared.ask(text)
      XCTAssertEqual(reply.answers, [], text)
    }
  }

  func testLines() async {
    let reply = await Engine.shared.ask("started at 1767225600\nexited with exit code 137\nbye")
    XCTAssertNil(reply.answers)
    XCTAssertEqual(reply.lines?.count, 3)
    XCTAssertEqual(reply.lines?[1].text, "exited with exit code 137")
    XCTAssert(reply.lines?[1].note?.contains("sigkill") == true)
    XCTAssertNil(reply.lines?[2].note)
  }

  func testCrashReport() async {
    let reply = await Engine.shared.ask("Hardware Model:      iPhone17,1\nException Type:  EXC_BREAKPOINT (SIGTRAP)\nExit status 137")
    XCTAssertEqual(reply.lines?[0].note, "iphone 16 pro")
    XCTAssert(reply.lines?[1].note?.hasPrefix("a check in the program failed") == true, reply.lines?[1].note ?? "nothing")
    XCTAssert(reply.lines?[2].note?.contains("sigkill") == true)
  }

  /// None of these can break it, like bytes inside of base64 that aren't text.
  func testWindowsEvent() async {
    let reply = await Engine.shared.ask("Event ID:      4625\nLogon Type:\t\t3\nstatus: NXDOMAIN")
    XCTAssertEqual(reply.lines?.map(\.note), ["a logon failed, the status says why", "over the network, like for a shared folder", "this name doesn't exist"])
  }

  func testKubernetes() async {
    let reply = await Engine.shared.ask("NAME    READY   STATUS             RESTARTS   AGE\napi-0   0/1     CrashLoopBackOff   5          3m\nweb-0   1/1     Running            0          3m")
    XCTAssertEqual(reply.lines?[1].note, "it keeps ending, so kubernetes waits longer before each new start, up to 5 minutes")
    XCTAssertNil(reply.lines?[2].note)
  }

  func testStrange() async {
    for text in ["//79/A==", "ü", "\u{0}", "\u{200b}", "👩‍💻", String(repeating: "0x", count: 5000), String(repeating: "7\n", count: 3000)] {
      let reply = await Engine.shared.ask(text)
      XCTAssert(reply.answers != nil || reply.lines != nil, String(text.prefix(20)))
    }
    let answer = await first("0x5f3759df")
    XCTAssertNotNil(answer)
  }

  /// PICTURES=folder swift test draws the views into png files, to see them without opening the app.
  @MainActor
  func testPictures() async throws {
    guard let folder = ProcessInfo.processInfo.environment["PICTURES"] else { throw XCTSkip("no folder") }
    var views: [(String, AnyView)] = [("field", AnyView(FieldView()))]
    for (name, text) in [
      ("time", "1767225600"), ("cron", "*/15 9-17 * * 1-5"), ("quake", "0x5f3759df"), ("mode", "0640"), ("color", "#fb2c36"), ("mac", "-1009"), ("crash", "0x8badf00d"),
      ("exit", "exit code 137"), ("nothing", "hello there"), ("log", "started at 1767225600\nchmod 0640 secrets.env\nexited with exit code 137\nbye"),
      ("report", "Hardware Model:      iPhone17,1\nException Type:  EXC_BAD_ACCESS (SIGSEGV)\nException Codes: KERN_INVALID_ADDRESS at 0x0000000000000010\nTermination Reason: Namespace CODESIGNING, Code 2 Invalid Page"),
      ("cocoa", "Error Domain=NSCocoaErrorDomain Code=3840"), ("command", "tar -xzvf backup.tar.gz"), ("number", "137"), ("jwt", "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwiZXhwIjoxNzY3MjI1NjAwfQ.c2lnbmF0dXJl"),
    ] {
      views.append((name, AnyView(SelectionView(text: text, reply: await Engine.shared.ask(text)))))
    }
    for (name, view) in views {
      for dark in [false, true] {
        let host = NSHostingView(rootView: view.background(Color(nsColor: .windowBackgroundColor)))
        host.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        host.frame.size = host.fittingSize
        let window = NSWindow(contentRect: host.frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.appearance = host.appearance
        window.contentView = host
        for _ in 0..<3 {
          try await Task.sleep(nanoseconds: 60_000_000)
          window.setContentSize(host.fittingSize)
          host.layoutSubtreeIfNeeded()
        }
        let image = try XCTUnwrap(host.bitmapImageRepForCachingDisplay(in: host.bounds))
        host.cacheDisplay(in: host.bounds, to: image)
        let png = try XCTUnwrap(image.representation(using: .png, properties: [:]))
        try png.write(to: URL(fileURLWithPath: folder).appendingPathComponent("\(name)-\(dark ? "dark" : "light").png"))
      }
    }
  }
}
