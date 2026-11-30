import SwiftData
import Foundation

public typealias CurrentVersion = ModelsV3

public typealias Event = CurrentVersion.Event
public typealias Occurrence = CurrentVersion.Occurrence
public typealias RepeatPeriod = CurrentVersion.RepeatPeriod

public enum MigrationPlan: SchemaMigrationPlan {
    public static let schemas: [any VersionedSchema.Type] = [
        ModelsV1.self,
        ModelsV2.self,
        ModelsV3.self,
    ]

    public static let stages: [MigrationStage] = [
        .custom(
            fromVersion: ModelsV1.self,
            toVersion: ModelsV2.self,
            willMigrate: nil,
            didMigrate: { context in
                let events: [ModelsV2.Event] = try context.fetch(.init())
                events.forEach { event in
                    event.lastOccurrenceDate = event.occurrences?.map(\.date).sorted().last
                }
                try context.save()
            }
        ),
        .lightweight(fromVersion: ModelsV2.self, toVersion: ModelsV3.self),
    ]
}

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

enum ModelsV2: VersionedSchema {
    public static let models: [any PersistentModel.Type] = [Event.self, Occurrence.self]
    public static let versionIdentifier: Schema.Version = .init(2, 0, 0)

    @Model
    public class Event {
        public var name: String = ""
        public var creationDate: Date = Date()
        public var repeatInterval: Int?
        public var repeatPeriod: RepeatPeriod?
        public var lastOccurrenceDate: Date?

        @Relationship(deleteRule: .cascade, inverse: \Occurrence.event)
        public var occurrences: [Occurrence]? = []

        public init(
            name: String,
            creationDate: Date = .init(),
            repeatInterval: Int? = nil,
            repeatPeriod: RepeatPeriod? = nil,
            lastOccurrenceDate: Date? = nil
        ) {
            self.name = name
            self.creationDate = creationDate
            self.repeatInterval = repeatInterval
            self.repeatPeriod = repeatPeriod
            self.lastOccurrenceDate = lastOccurrenceDate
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
    class Occurrence {
        var event: Event? = nil

        var date: Date = Date()

        init(event: Event, date: Date) {
            self.event = event
            self.date = date
        }
    }
}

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
