import Foundation
import SwiftData

public enum ModelsV1: VersionedSchema {
    public static let models: [any PersistentModel.Type] = [Event.self, Occurrence.self]
    public static let versionIdentifier: Schema.Version = .init(1, 0, 0)

    @Model
    public class Event {
        public var name: String = ""
        public var creationDate: Date = Date()
        public var repeatInterval: Int?
        public var repeatPeriod: RepeatPeriod?

        @Relationship(deleteRule: .cascade, inverse: \Occurrence.event)
        public var occurrences: [Occurrence]? = []

        public init(
            name: String,
            creationDate: Date = .init(),
            repeatInterval: Int? = nil,
            repeatPeriod: RepeatPeriod? = nil
        ) {
            self.name = name
            self.creationDate = creationDate
            self.repeatInterval = repeatInterval
            self.repeatPeriod = repeatPeriod
        }

        public var lastOccurrence: Occurrence? {
            occurrences?.sorted(by: { $0.date < $1.date }).last
        }
    }

    public enum RepeatPeriod: String, Codable, CaseIterable {
        case day
        case week
        case month
        case year
    }

    @Model
    public class Occurrence {
        public var event: Event? = nil

        public var date: Date = Date()

        public init(event: Event, date: Date) {
            self.event = event
            self.date = date
        }
    }
}
