import SwiftData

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
            },
        ),
        .lightweight(fromVersion: ModelsV2.self, toVersion: ModelsV3.self),
    ]
}
