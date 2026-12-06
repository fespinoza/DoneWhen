import Foundation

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
