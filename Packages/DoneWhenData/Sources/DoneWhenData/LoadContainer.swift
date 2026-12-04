import Foundation
import SwiftData

public enum BundleEnvironmentError: LocalizedError {
    case missingValueForCloudKitKey
    case valueFoundButWrongFormat
    case environmentNotRecognized(_ value: String)
}

public extension Bundle {
    private var cloudKitEnvironmentKey: String { "CLOUDKIT_ENVIRONMENT" }

    var cloudKitEnvironment: CloudKitEnvironment {
        get throws {
            guard let value = object(forInfoDictionaryKey: cloudKitEnvironmentKey) else {
                throw BundleEnvironmentError.missingValueForCloudKitKey
            }

            guard let stringValue = value as? String else {
                throw BundleEnvironmentError.valueFoundButWrongFormat
            }

            for environment in CloudKitEnvironment.allCases {
                if environment.rawValue.caseInsensitiveCompare(stringValue) == .orderedSame {
                    return environment
                }
            }

            throw BundleEnvironmentError.environmentNotRecognized(stringValue)
        }
    }
}

public enum CloudKitEnvironment: String, CustomStringConvertible, CaseIterable {
    case development = "Development"
    case production = "Production"

    var storeFileName: String {
        switch self {
        case .development: "debug-store.sqlite"
        case .production: "release-store.sqlite"
        }
    }

    public var description: String { rawValue }
}

public enum Mode {
    case inMemory
    case cloudKitSync(CloudKitEnvironment)
}

public struct ContainerLoader {
    public enum LoadError: LocalizedError {
        case appGroupNotAvailable
    }

    static let appGroupID = "group.com.fespinozacast.projects.youtube.done-when"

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

    public static func load(with mode: Mode) throws -> ModelContainer {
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
            print("Running in \(cloudKitEnvironment) CloudKit environment")

            let storePath = cloudKitEnvironment.storeFileName
            let containerURL = try appGroupStoreDirectory()
            let storeURL = containerURL.appending(path: storePath)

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
}
