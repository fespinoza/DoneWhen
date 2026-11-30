//
//  DoneWhenWidgets.swift
//  DoneWhenWidgets
//
//  Created by Felipe Espinoza on 29/11/2026.
//

import WidgetKit
import SwiftUI
import SwiftData
import DoneWhenData

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), emoji: "😀")
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let entry = SimpleEntry(date: Date(), emoji: "😀")
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        var entries: [SimpleEntry] = []

        // Generate a timeline consisting of five entries an hour apart, starting from the current date.
        let currentDate = Date()
        for hourOffset in 0 ..< 5 {
            let entryDate = Calendar.current.date(byAdding: .hour, value: hourOffset, to: currentDate)!
            let entry = SimpleEntry(date: entryDate, emoji: "😀")
            entries.append(entry)
        }

        let timeline = Timeline(entries: entries, policy: .atEnd)
        completion(timeline)
    }

    func loadData(inMemory: Bool) -> [Event] {
        let schema = Schema([
            Event.self,
            Occurrence.self,
        ])

        let modelConfiguration: ModelConfiguration

        do {

            if inMemory {
                modelConfiguration = .init(
                    schema: schema,
                    isStoredInMemoryOnly: true,
                    cloudKitDatabase: .none
                )
            } else {
                let cloudKitEnvironment = (Bundle.main.object(forInfoDictionaryKey: "CLOUDKIT_ENVIRONMENT") as? String) ?? "development"

                let appGroupID = "group.com.fespinozacast.projects.youtube.done-when"

                let storePath: String
                if cloudKitEnvironment.lowercased() == "development" {
                    print("running in development CloudKit environment")
                    storePath = "debug-store.sqlite"
                } else {
                    print("running in '\(cloudKitEnvironment)'")
                    storePath = "release-store.sqlite"
                }

                guard let groupURL = FileManager.default.containerURL(
                    forSecurityApplicationGroupIdentifier: appGroupID
                ) else {
                    fatalError("App Group container not available — check entitlements")
                }

                let storeDirectory = groupURL.appending(path: "Library/Application Support", directoryHint: .isDirectory)
                try FileManager.default.createDirectory(at: storeDirectory, withIntermediateDirectories: true)

                let storeURL = storeDirectory.appending(path: storePath)

                modelConfiguration = ModelConfiguration(
                    schema: schema,
                    url: storeURL
                )
            }

            let container = try ModelContainer(
                for: schema,
                migrationPlan: MigrationPlan.self,
                configurations: [modelConfiguration]
            )

            let context = ModelContext(container)

            let descriptor = FetchDescriptor<Event>()
            let habits = try context.fetch(descriptor)

            return habits
        } catch {
            return []
        }
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let emoji: String
}

struct DoneWhenWidgetsEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        VStack {
            HStack {
                Text("Time:")
                Text(entry.date, style: .time)
            }

            Text("Emoji:")
            Text(entry.emoji)
        }
    }
}

struct DoneWhenWidgets: Widget {
    let kind: String = "DoneWhenWidgets"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(macOS 14.0, iOS 17.0, *) {
                DoneWhenWidgetsEntryView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                DoneWhenWidgetsEntryView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("My Widget")
        .description("This is an example widget.")
    }
}

#Preview(as: .systemSmall) {
    DoneWhenWidgets()
} timeline: {
    SimpleEntry(date: .now, emoji: "😀")
    SimpleEntry(date: .now, emoji: "🤩")
}
