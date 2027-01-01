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
    var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            ZStack {
                Circle().fill(Color.white)
                Circle().fill(Color.red).mask(Rectangle().frame(height: size / 2).offset(y: -size / 4))
                Rectangle().fill(Color.black).frame(height: max(size * 0.09, 2))
                Circle().fill(Color.white).frame(width: size * 0.34, height: size * 0.34).overlay(Circle().stroke(Color.black, lineWidth: max(size * 0.07, 2)))
                Circle().stroke(Color.black, lineWidth: max(size * 0.04, 1))
            }
            .frame(width: size, height: size)
            .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
    }
}

struct PokeWalkerComplicationView: View {
    @Environment(\.widgetFamily) private var family
    var entry: PokeWalkerEntry
    var body: some View {
        Group {
            switch family {
            case .accessoryInline:
                Text("PokeWalker")
            case .accessoryRectangular:
                HStack(spacing: 6) {
                    PokeballView().frame(width: 27, height: 27)
                    Text("PokeWalker").font(.headline).lineLimit(1).minimumScaleFactor(0.7)
                }
            default:
                PokeballView().padding(2).scaleEffect(0.40)
            }
        }
        .containerBackground(.clear, for: .widget)
        .widgetAccentable()
    }
}

@main
struct PokeWalkerComplicationWidget: Widget {
    let kind: String = "PokeWalkerComplication"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PokeWalkerProvider()) { entry in
            PokeWalkerComplicationView(entry: entry)
        }
        .configurationDisplayName("PokeWalker")
        .description("Open PokeWalker")
        .supportedFamilies([.accessoryCircular, .accessoryCorner, .accessoryInline, .accessoryRectangular])
    }
}
