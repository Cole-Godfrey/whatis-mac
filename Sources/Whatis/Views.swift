import SwiftUI

/// What shows up next to the text you selected.
struct SelectionView: View {
  let text: String
  let reply: Reply

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      if reply.lines == nil {
        Text(text.trimmingCharacters(in: .whitespacesAndNewlines))
          .font(.system(size: 12, design: .monospaced))
          .foregroundStyle(.secondary)
          .lineLimit(2)
          .truncationMode(.middle)
      }
      ReplyView(reply: reply)
    }
    .padding(16)
    .frame(width: 420, alignment: .leading)
  }
}

/// The field under the menu bar item, with some values to try before you type one.
struct FieldView: View {
  @State var text = ""
  @State var reply: Reply?
  @FocusState private var typing: Bool

  private static let examples = [
    ("1767225600", "a unix time"), ("*/15 9-17 * * 1-5", "a cron schedule"), ("0x8badf00d", "from a crash report"),
    ("-1009", "an error code"), ("0640", "a file mode"), ("#fb2c36", "a color"),
  ]

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      TextField("paste a value", text: $text)
        .textFieldStyle(.plain)
        .font(.system(size: 17, design: .monospaced))
        .focused($typing)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(.quaternary.opacity(0.6), in: .rect(cornerRadius: 8))
      if let reply {
        ReplyView(reply: reply)
      } else {
        start
      }
      Footer()
    }
    .padding(16)
    .frame(width: 420, alignment: .leading)
    .onAppear { typing = true }
    .task(id: text) {
      reply = text.trimmingCharacters(in: .whitespaces).isEmpty ? nil : await Engine.shared.ask(text)
    }
  }

  private var start: some View {
    VStack(alignment: .leading, spacing: 10) {
      Text("or select one in any app and press ⇧⌘E. with a right click it's services > what is this.")
        .font(.system(size: 12))
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
      VStack(alignment: .leading, spacing: 0) {
        ForEach(Self.examples, id: \.0) { value, name in
          Button { text = value } label: {
            HStack {
              Text(value).font(.system(size: 12, design: .monospaced))
              Spacer()
              Text(name).font(.system(size: 12)).foregroundStyle(.secondary)
            }
          }
          .buttonStyle(RowStyle())
        }
      }
      .padding(.horizontal, -8)
    }
  }
}

struct ReplyView: View {
  let reply: Reply

  var body: some View {
    ViewThatFits(in: .vertical) {
      content
      ScrollView { content }
    }
    .frame(maxHeight: 420)
  }

  private var content: some View {
    Group {
      if let lines = reply.lines {
        LinesView(lines: lines)
      } else if let answers = reply.answers, !answers.isEmpty {
        VStack(alignment: .leading, spacing: 18) {
          ForEach(Array(answers.enumerated()), id: \.offset) { _, answer in
            AnswerView(answer: answer, rows: rows(of: answer), width: width(answers))
          }
        }
      } else {
        Text("nothing i know").foregroundStyle(.secondary)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func rows(of answer: Answer) -> [Answer.Row] {
    var rows = answer.rows.filter { $0.value != answer.short || $0.look != nil }
    if answer.short != nil { rows.insert(.init(label: "kind", value: answer.title), at: 0) }
    if reply.answers?.count != 1, let text = answer.text { rows.insert(.init(label: "value", value: text), at: 0) }
    return rows
  }

  /// as wide as the longest label
  private func width(_ answers: [Answer]) -> CGFloat {
    let labels = answers.flatMap(rows).map { ($0.label as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: 12)]).width.rounded(.up) }
    return min(110, labels.max() ?? 0)
  }
}

struct AnswerView: View {
  let answer: Answer
  let rows: [Answer.Row]
  let width: CGFloat

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      Text(answer.short ?? answer.title)
        .font(.system(size: 16, weight: .semibold))
        .textSelection(.enabled)
        .fixedSize(horizontal: false, vertical: true)
      VStack(alignment: .leading, spacing: 0) {
        ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
          RowView(row: row, width: width)
        }
      }
      .padding(.horizontal, -8)
    }
  }
}

/// A label and its value. A click copies the value.
private struct RowView: View {
  let row: Answer.Row
  let width: CGFloat
  @State private var copied = false

  var body: some View {
    Button {
      NSPasteboard.general.clearContents()
      NSPasteboard.general.setString(row.value, forType: .string)
      copied = true
      Task {
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        copied = false
      }
    } label: {
      HStack(alignment: .firstTextBaseline, spacing: 12) {
        Text(copied ? "copied" : row.label)
          .font(.system(size: 12))
          .foregroundStyle(.secondary)
          .frame(width: max(width, copied ? 42 : 0), alignment: .leading)
        if row.value.allSatisfy({ $0 == "█" }), let color = row.look?.fg.flatMap(Color.init(hex:)) {
          RoundedRectangle(cornerRadius: 4).fill(color).frame(width: 96, height: 20)
            .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 5 }
        } else {
          Text(row.value)
            .font(.system(size: 12, design: .monospaced))
            .foregroundColor(row.look?.fg.flatMap(Color.init(hex:)))
            .background(row.look?.bg.flatMap(Color.init(hex:)))
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        Spacer(minLength: 0)
      }
    }
    .buttonStyle(RowStyle())
    .help("click to copy")
  }
}

/// Text with several values, like a piece of a log, with a note after each line that has one.
private struct LinesView: View {
  let lines: [Reply.Line]

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
        VStack(alignment: .leading, spacing: 1) {
          Text(line.text.isEmpty ? " " : line.text)
            .font(.system(size: 11, design: .monospaced))
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .truncationMode(.tail)
          if let note = line.note {
            Text(note).font(.system(size: 13, weight: .medium)).fixedSize(horizontal: false, vertical: true)
          }
        }
      }
    }
  }
}

struct RowStyle: ButtonStyle {
  func makeBody(configuration: Configuration) -> some View {
    Row(configuration: configuration)
  }

  private struct Row: View {
    let configuration: Configuration
    @State private var over = false

    var body: some View {
      configuration.label
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .contentShape(.rect)
        .background(.quaternary.opacity(configuration.isPressed ? 1 : over ? 0.6 : 0), in: .rect(cornerRadius: 5))
        .onHover { over = $0 }
    }
  }
}

extension Answer.Row {
  init(label: String, value: String) {
    self.label = label
    self.value = value
  }
}

extension Color {
  /// #rrggbb
  init?(hex: String) {
    guard hex.count == 7, let n = UInt32(hex.dropFirst(), radix: 16) else { return nil }
    self.init(.sRGB, red: Double(n >> 16) / 255, green: Double(n >> 8 & 255) / 255, blue: Double(n & 255) / 255)
  }
}
