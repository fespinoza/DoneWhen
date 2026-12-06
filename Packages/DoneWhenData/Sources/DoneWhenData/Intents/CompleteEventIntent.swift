import Foundation
import AppIntents
import SwiftData
import WidgetKit

struct IntentKey {
    static let modelContainer: String = "ModelContainer"
}

public struct CompleteEventIntent: AppIntent {
    public static var title: LocalizedStringResource { "Mark event as completed" }
    public static var description: IntentDescription { .init("When perfomed, the event is completed for today") }

    public init() {}

    public init(event: Event) {
        let data = try! JSONEncoder().encode(event.persistentModelID)
        self.eventID = String(decoding: data, as: UTF8.self)
    }

    @Parameter(title: "Event ID", description: "Persistent Identifier value for the model")
    public var eventID: String

    @Dependency(key: IntentKey.modelContainer)
    private var modelContainer: ModelContainer

    public func perform() async throws -> some IntentResult {
        let context = ModelContext(modelContainer)
        let id = try JSONDecoder().decode(PersistentIdentifier.self, from: Data(eventID.utf8))

        guard
            let event = context.model(for: id) as? Event
        else { return .result() } // how to indicate failure?

        let occurrence = Occurrence(event: event, date: Date())
        context.insert(occurrence)
        event.recomputeLastOccurrenceDate()

        try context.save()

        WidgetCenter.shared.reloadAllTimelines()

        return .result()
    }
}
