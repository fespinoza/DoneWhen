import Foundation
import SwiftData

public enum ModelsV3: VersionedSchema {
    public static let models: [any PersistentModel.Type] = [Event.self, Occurrence.self]
    public static let versionIdentifier: Schema.Version = .init(3, 0, 0)

    @Model
    public class Event {
        public var name: String = ""
        public var creationDate: Date = Date()
        public var repeatInterval: Int?
        public var repeatPeriod: RepeatPeriod?
        public var lastOccurrenceDate: Date?
        public var descriptionContent: String = ""

        @Relationship(deleteRule: .cascade, inverse: \Occurrence.event)
        public var occurrences: [Occurrence]? = []

        public init(
            name: String,
            creationDate: Date = .init(),
            repeatInterval: Int? = nil,
            repeatPeriod: RepeatPeriod? = nil,
            lastOccurrenceDate: Date? = nil,
            descriptionContent: String = ""
        ) {
            self.name = name
            self.creationDate = creationDate
            self.repeatInterval = repeatInterval
            self.repeatPeriod = repeatPeriod
            self.lastOccurrenceDate = lastOccurrenceDate
            self.descriptionContent = descriptionContent
        }

        public var lastOccurrence: Occurrence? {
            occurrences?.sorted(by: { $0.date < $1.date }).last
        }

        public func recomputeLastOccurrenceDate() {
            lastOccurrenceDate = occurrences?.map(\.date).max()
        }

        public func daysSinceLastOccurrence(with calendar: Calendar = .current, to date: Date = .init()) -> Int? {
            guard let lastOccurrenceDate else { return nil }

            let start = calendar.startOfDay(for: lastOccurrenceDate)
            let end = calendar.startOfDay(for: date)

            return calendar.dateComponents([.day], from: start, to: end).day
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
