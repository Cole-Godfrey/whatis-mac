import CLua
import Foundation

/// What a value means, like it's in whatis.nvim: a title, a short answer and rows with a label each.
struct Answer: Decodable, Equatable {
  var title: String
  var short: String?
  var text: String?
  var rows: [Row]

  struct Row: Decodable, Equatable {
    var label: String
    var value: String
    var look: Look?

    init(from decoder: Decoder) throws {
      var parts = try decoder.unkeyedContainer()
      label = try parts.decode(String.self)
      value = try parts.decode(String.self)
      look = parts.isAtEnd ? nil : try? parts.decode(Look.self)
    }
  }

  struct Look: Decodable, Equatable {
    var fg: String?
    var bg: String?
  }
}

/// One value gets answers, and several lines get a note each.
struct Reply: Decodable {
  var answers: [Answer]?
  var lines: [Line]?

  struct Line: Decodable {
    var text: String
    var note: String?

    init(from decoder: Decoder) throws {
      var parts = try decoder.unkeyedContainer()
      text = try parts.decode(String.self)
      note = parts.isAtEnd ? nil : try? parts.decode(String.self)
    }
  }
}

/// Runs the lua code of whatis.nvim, which is in the folder `lua`.
actor Engine {
  static let shared = Engine()

  private var lua: OpaquePointer?

  private static let start = """
    local files, loaded = files, {}
    _G.files = nil
    os = { date = os.date, time = os.time, clock = os.clock }
    function require(name)
      if loaded[name] == nil then
        local code = files[name] or files[name .. '.init'] or error('no ' .. name)
        loaded[name] = assert(loadstring(code, '=' .. name))(name) or true
      end
      return loaded[name]
    end
    require('vim')
    local whatis = require('whatis')
    -- what gets a note when several lines are selected
    whatis.setup({ inline = {
      'aws id', 'capabilities', 'constant', 'cron', 'device', 'dns answer', 'downloaded file', 'duration', 'error code', 'error name', 'exit code', 'file attribute',
      'http status', 'ip', 'key code', 'kubernetes', 'linter code', 'mode', 'oid', 'protocol', 'sid', 'signal', 'size', 'support', 'system call', 'time zone', 'unix time', 'uuid', 'version', 'windows',
    } })
    function ask(text)
      if not vim.trim(text):gsub('\\\\\\r?\\n', ' '):find('\\n') then
        return vim.json.encode({ answers = whatis.explain(text) })
      end
      local lines = {}
      for i, line in ipairs(vim.split(vim.trim(text), '\\r?\\n')) do
        lines[i] = { line, i <= 500 and whatis.notes(line) or nil }
      end
      return vim.json.encode({ lines = lines })
    end
    ask('0x5f3759df')
    """

  func ask(_ text: String) -> Reply {
    guard let lua = state() else { return Reply(answers: []) }
    lua_getfield(lua, LUA_GLOBALSINDEX, "ask")
    push(text, to: lua)
    defer { lua_settop(lua, 0) }
    guard lua_pcall(lua, 1, 1, 0) == 0 else {
      NSLog("whatis: %@", string(lua))
      return Reply(answers: [])
    }
    // a value can have bytes in it that aren't text, like after decoding base64
    return (try? JSONDecoder().decode(Reply.self, from: Data(string(lua).utf8))) ?? Reply(answers: [])
  }

  private func state() -> OpaquePointer? {
    if lua == nil, let new = luaL_newstate() {
      let parts: [lua_CFunction] = [luaopen_base, luaopen_table, luaopen_string, luaopen_math, luaopen_os]
      for part in parts {
        lua_pushcclosure(new, part, 0)
        lua_call(new, 0, 0)
      }
      lua_createtable(new, 0, 0)
      for (name, code) in Self.files() {
        push(code, to: new)
        lua_setfield(new, -2, name)
      }
      lua_setfield(new, LUA_GLOBALSINDEX, "files")
      guard luaL_loadstring(new, Self.start) == 0, lua_pcall(new, 0, 0, 0) == 0 else {
        NSLog("whatis: %@", string(new))
        lua_close(new)
        return nil
      }
      lua = new
    }
    return lua
  }

  private func push(_ text: String, to lua: OpaquePointer) {
    var text = text
    text.withUTF8 { bytes in
      bytes.withMemoryRebound(to: CChar.self) { lua_pushlstring(lua, $0.baseAddress ?? UnsafePointer(bitPattern: 1), $0.count) }
    }
  }

  private func string(_ lua: OpaquePointer) -> String {
    var length = 0
    guard let start = lua_tolstring(lua, -1, &length) else { return "" }
    return start.withMemoryRebound(to: UInt8.self, capacity: length) {
      String(decoding: UnsafeBufferPointer(start: $0, count: length), as: UTF8.self)
    }
  }

  /// The lua files by the names that `require` has for them, like whatis.kinds.time.
  private static func files() -> [String: String] {
    let folder = Bundle.main.resourceURL.map { $0.appendingPathComponent("lua") }
      .flatMap { FileManager.default.fileExists(atPath: $0.path) ? $0 : nil }
      ?? URL(fileURLWithPath: #filePath).appendingPathComponent("../../../lua").standardizedFileURL // while testing
    var out: [String: String] = [:]
    for case let path as String in FileManager.default.enumerator(atPath: folder.path) ?? .init() where path.hasSuffix(".lua") {
      let name = path.dropLast(4).replacingOccurrences(of: "/", with: ".")
      out[name] = try? String(contentsOf: folder.appendingPathComponent(path), encoding: .utf8)
    }
    return out
  }
}
