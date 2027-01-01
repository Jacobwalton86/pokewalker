import WidgetKit
import SwiftUI

struct PokeWalkerEntry: TimelineEntry {
  let date: Date
}

struct PokeWalkerProvider: TimelineProvider {
  func placeholder(in context: Context) -> PokeWalkerEntry {
    PokeWalkerEntry(date: Date())
  }
  func getSnapshot(in context: Context, completion: @escaping (PokeWalkerEntry) -> Void) {
    completion(PokeWalkerEntry(date: Date()))
  }
  func getTimeline(in context: Context, completion: @escaping (Timeline<PokeWalkerEntry>) -> Void) {
    completion(Timeline(entries: [PokeWalkerEntry(date: Date())], policy: .never))
  }
}

struct PokeballView: View {
  var scale: CGFloat = 0.85
  var body: some View {
    GeometryReader { geo in
      let s = min(geo.size.width, geo.size.height) * scale
      ZStack {
        Circle().fill(Color.white)
        Rectangle().fill(Color.red)
          .frame(width: s, height: s * 0.34)
          .offset(y: -s * 0.33)
        Rectangle().fill(Color.black)
          .frame(width: s, height: s * 0.05)
          .offset(y: -s * 0.16)
        RoundedRectangle(cornerRadius: s * 0.04)
          .fill(Color(red: 0.78, green: 0.85, blue: 0.65))
          .overlay(RoundedRectangle(cornerRadius: s * 0.04).stroke(Color.black, lineWidth: max(1, s * 0.03)))
          .frame(width: s * 0.54, height: s * 0.36)
          .offset(y: s * 0.02)
        Circle().fill(Color.gray)
          .overlay(Circle().stroke(Color.black, lineWidth: max(1, s * 0.02)))
          .frame(width: s * 0.11, height: s * 0.11)
          .offset(x: -s * 0.18, y: s * 0.32)
        Circle().fill(Color.red)
          .overlay(Circle().stroke(Color.black, lineWidth: max(1, s * 0.02)))
          .frame(width: s * 0.11, height: s * 0.11)
          .offset(y: s * 0.32)
        Circle().fill(Color.gray)
          .overlay(Circle().stroke(Color.black, lineWidth: max(1, s * 0.02)))
          .frame(width: s * 0.11, height: s * 0.11)
          .offset(x: s * 0.18, y: s * 0.32)
        Circle().stroke(Color.black, lineWidth: max(1, s * 0.06))
      }
      .frame(width: s, height: s)
      .clipShape(Circle())
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
  }
}

struct PokeWalkerComplicationView: View {
  @Environment(\.widgetFamily) var family
  var entry: PokeWalkerEntry

  var body: some View {
    switch family {
    case .accessoryInline:
      Text("PokeWalker")
    case .accessoryRectangular:
      HStack(spacing: 6) {
        PokeballView(scale: 1).frame(width: 36, height: 36)
        VStack(alignment: .leading, spacing: 1) {
          Text("PokeWalker")
            .font(.system(size: 13, weight: .semibold))
          Text("Tap to walk")
            .font(.system(size: 11))
            .foregroundColor(.secondary)
        }
        Spacer()
      }
    default:
      PokeballView()
        .padding(2)
    }
  }
}

@main
struct PokeWalkerComplication: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "PokeWalkerComplication", provider: PokeWalkerProvider()) { entry in
      PokeWalkerComplicationView(entry: entry)
        .containerBackground(.clear, for: .widget)
    }
    .configurationDisplayName("PokeWalker")
    .description("Open PokeWalker")
    .supportedFamilies([.accessoryCircular, .accessoryCorner, .accessoryRectangular, .accessoryInline])
  }
}
