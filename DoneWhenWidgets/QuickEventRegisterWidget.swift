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
import AppIntents

extension ProcessInfo {
    static var isRunningForPreviews: Bool {
        processInfo.environment["XCODE_RUNNING_FOR_PREVIEWS"] == "1"
    }
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> ProposedEventsEntry {
        ProposedEventsEntry(date: Date(), events: [.init(name: "Take out the trash")])
    }

    func getSnapshot(in context: Context, completion: @escaping (ProposedEventsEntry) -> ()) {
        completion(dataAsEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        let entries: [ProposedEventsEntry] = [
            dataAsEntry()
        ]
        let timeline = Timeline(entries: entries, policy: .after(.now.addingTimeInterval(60 * 60)))
        completion(timeline)
    }

    func dataAsEntry() -> ProposedEventsEntry {
        ProposedEventsEntry(
            date: Date(),
            events: loadData()
        )
    }

    func loadData() -> [Event] {
        let inMemory: Bool = ProcessInfo.isRunningForPreviews

        do {
            let mode: Mode = if inMemory {
                .inMemory
            } else {
                .cloudKitSync(try Bundle.main.cloudKitEnvironment)
            }
            let container = try ContainerLoader.load(with: mode)

            let context = ModelContext(container)

            /*
             There are different events that happens at different times.
             I want to surface the ones that are most likely to happen soon
             depending on the story and how often they are repeated related to the current date
             */

            var descriptor = FetchDescriptor<Event>()
            descriptor.fetchLimit = 3
            descriptor.sortBy = [.init(\.lastOccurrenceDate)]

            let events = try context.fetch(descriptor)

            AppDependencyManager.shared.add(key: "ModelContainer", dependency: container)

            return events
        } catch {
            print(error)
            return []
        }
    }
}

struct ProposedEventsEntry: TimelineEntry {
    let date: Date
    let events: [Event]
}

struct QuickEventRegisterEntryView : View {
    var entry: Provider.Entry

    var body: some View {
        VStack(alignment: .leading) {
            if entry.events.isEmpty {
                Text("No events found")
                    .italic()
                    .frame(maxHeight: .infinity, alignment: .center)
            } else {
                ForEach(entry.events.enumerated(), id: \.element.id) { offset, event in
                    HStack {
                        Text(event.name)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        Button(intent: CompleteEventIntent(event: event)) {
                            Text("Track")
                        }
                        .buttonStyle(.bordered)
                    }

                    if offset < entry.events.count - 1 {
                        Divider()
                    }
                }
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }
}

struct QuickEventRegisterWidget: Widget {
    let kind: String = "DoneWhenWidgets"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            QuickEventRegisterEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Quick Register Events")
        .description(
            "Here is a list of the most likely to happen events, to be tracked directly from your home screen"
        )
    }
}

#Preview(as: .systemMedium) {
    QuickEventRegisterWidget()
} timeline: {
    ProposedEventsEntry(
        date: .now,
        events: [
            .init(name: "Take out the trash"),
            .init(name: "Shave"),
            .init(name: "Vacuum clean by only upstairs, today")
        ]
    )
    ProposedEventsEntry(date: .now, events: [])
}
