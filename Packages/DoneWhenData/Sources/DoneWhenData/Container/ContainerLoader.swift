import Foundation
import SwiftData
import CoreData

public struct ContainerLoader {
    static let appGroupID = "group.com.fespinozacast.projects.youtube.done-when"

    private static let appGroupMigrationAttemptedKey = "user_has_attempted_to_migrate_to_app_groups"
    private static let appGroupMigrationDoneKey = "user_has_migrated_to_app_groups"

    private static var userDefaults: UserDefaults? { UserDefaults(suiteName: appGroupID) }

    private static var hasAttemptedMigrationBefore: Bool {
        get { userDefaults?.bool(forKey: appGroupMigrationAttemptedKey) ?? false }
        set { userDefaults?.setValue(newValue, forKey: appGroupMigrationAttemptedKey) }
    }

    private static var hasMigratedToAppGroups: Bool {
        get { userDefaults?.bool(forKey: appGroupMigrationDoneKey) ?? false }
        set { userDefaults?.setValue(newValue, forKey: appGroupMigrationDoneKey) }
    }

    public static func load(with mode: ContainerMode, isRunningFromApp: Bool) throws -> ModelContainer {
        let schema = Schema([
            Event.self,
            Occurrence.self,
        ])

        let modelConfiguration: ModelConfiguration

        switch mode {
        case .inMemory:
            modelConfiguration = .init(
                schema: schema,
                isStoredInMemoryOnly: true,
                cloudKitDatabase: .none
            )

        case let .cloudKitSync(cloudKitEnvironment):
            let storePath = cloudKitEnvironment.storeFileName
            let containerURL = try appGroupStoreDirectory()
            let storeURL = containerURL.appending(path: storePath)

            print("Running in \(cloudKitEnvironment) CloudKit environment:\n\(storeURL)")

            if isRunningFromApp {
                try migrateLegacyStoreIfNeeded(fileName: cloudKitEnvironment.storeFileName, to: storeURL)
            } else {
                // widgets or extensions shouldn't try the migraiton
                // yet not load the container until the migration is attempted before
                if hasAttemptedMigrationBefore {
                    print("Not running from the app, but the migration has been attempted before, so all good")
                } else {
                    throw LoadError.migrationNotAttemptedYet
                }
            }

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

        return container
    }

    private static func appGroupStoreDirectory() throws -> URL {
        guard let groupURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupID
        ) else {
            throw LoadError.appGroupNotAvailable
        }

        let storeDirectory = groupURL.appending(path: "Library/Application Support", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: storeDirectory, withIntermediateDirectories: true)

        return storeDirectory
    }

    static func migrateLegacyStoreIfNeeded(fileName: String, to newURL: URL) throws {
        hasAttemptedMigrationBefore = true

        let oldURL = URL.applicationSupportDirectory.appending(path: fileName)
        guard !hasMigratedToAppGroups else {
            print("Already migrated to app groups")
            return
        }

        guard FileManager.default.fileExists(atPath: oldURL.path) else {
            print("Nothing to migrate")
            return
        }

        print("Migrating from:\n\(oldURL)\nto\n\(newURL)")

        let coordinator = NSPersistentStoreCoordinator(managedObjectModel: NSManagedObjectModel())
        // Copies the sqlite file plus its -wal/-shm files and keeps the store's metadata (ID + CloudKit sync records)
        try coordinator.replacePersistentStore(
            at: newURL,
            destinationOptions: nil,
            withPersistentStoreFrom: oldURL,
            sourceOptions: nil,
            type: .sqlite
        )
        try coordinator.destroyPersistentStore(at: oldURL, type: .sqlite, options: nil)
        print("Finished migrating old store to the new one")
        hasMigratedToAppGroups = true
    }
}

extension ContainerLoader {
    public enum LoadError: LocalizedError {
        case appGroupNotAvailable
        case migrationNotAttemptedYet
    }
}
