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
