import SwiftUI
import WidgetKit

struct PracticeEntry: TimelineEntry {
    let date: Date
}

struct PracticeProvider: TimelineProvider {
    func placeholder(in context: Context) -> PracticeEntry { PracticeEntry(date: .now) }

    func getSnapshot(in context: Context, completion: @escaping (PracticeEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PracticeEntry>) -> Void) {
        completion(Timeline(entries: [placeholder(in: context)], policy: .never))
    }
}

private enum Copy {
    static var title: String {
        switch Locale.current.language.languageCode?.identifier {
        case "de": "Kurze Pause"
        case "es": "Una pausa"
        case "fr": "Une pause"
        case "tr": "Kısa bir mola"
        default: "Take a pause"
        }
    }

    static var description: String {
        switch Locale.current.language.languageCode?.identifier {
        case "de": "Öffne eine kurze Übung in NailFree."
        case "es": "Abre una práctica breve en NailFree."
        case "fr": "Ouvrez un exercice rapide dans NailFree."
        case "tr": "NailFree’de kısa bir egzersiz aç."
        default: "Open a brief practice in NailFree."
        }
    }
}

@main
struct NailFreeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "NailFreePractice", provider: PracticeProvider()) { _ in
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: "hand.raised.fill")
                    .font(.title2)
                    .accessibilityHidden(true)
                Text(Copy.title).font(.headline)
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .containerBackground(for: .widget) {
                Color(red: 0.94, green: 0.85, blue: 0.81)
            }
            .foregroundStyle(Color(red: 0.29, green: 0.15, blue: 0.12))
            .widgetURL(URL(string: "nailfree://sos"))
        }
        .configurationDisplayName(Copy.title)
        .description(Copy.description)
        .supportedFamilies([.systemSmall])
    }
}
