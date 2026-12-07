//
//  QuickEventRegisterWidget.swift
//  DoneWhenWidgets
//
//  Created by Felipe Espinoza on 29/11/2026.
//

import AppIntents
import DoneWhenData
import SwiftData
import SwiftUI
import WidgetKit

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> ProposedEventsEntry {
        ProposedEventsEntry(date: Date(), events: [.init(name: "Take out the trash")])
    }

    func getSnapshot(in context: Context, completion: @escaping (ProposedEventsEntry) -> Void) {
        completion(dataAsEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let entries: [ProposedEventsEntry] = [
            dataAsEntry(),
        ]
        let timeline = Timeline(entries: entries, policy: .after(.now.addingTimeInterval(60 * 60)))
        completion(timeline)
    }

    func dataAsEntry() -> ProposedEventsEntry {
        ProposedEventsEntry(
            date: Date(),
            events: loadData(),
        )
    }

    func loadData() -> [Event] {
        let inMemory: Bool = ProcessInfo.isRunningForPreviews

        do {
            let mode: ContainerMode = if inMemory {
                .inMemory
            } else {
                try .cloudKitSync(Bundle.main.cloudKitEnvironment)
            }
            let container = try ContainerLoader.load(with: mode, isRunningFromApp: false)

            let context = ModelContext(container)

            let allEvents = try context.fetch(FetchDescriptor<Event>())
            let events = EventLikelihood.mostLikely(allEvents, limit: 3)

            AppDependencyManager.shared.set(container)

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

struct QuickEventRegisterEntryView: View {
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
            "Here is a list of the most likely to happen events, to be tracked directly from your home screen",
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
            .init(name: "Vacuum clean by only upstairs, today"),
        ],
    )
    ProposedEventsEntry(date: .now, events: [])
}
