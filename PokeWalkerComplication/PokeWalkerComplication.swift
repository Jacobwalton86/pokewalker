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
      let size = min(geo.size.width, geo.size.height) * scale
      Image("ComplicationIcon")
        .renderingMode(.original)
        .resizable()
        .scaledToFit()
        .frame(width: size, height: size)
        .clipShape(Circle())
        .widgetAccentedRenderingMode(.fullColor)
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
