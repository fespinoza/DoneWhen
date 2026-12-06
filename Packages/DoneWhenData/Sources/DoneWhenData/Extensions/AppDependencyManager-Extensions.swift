import WidgetKit
import AppIntents
import SwiftData

extension AppDependencyManager {
    public func set(_ modelContainer: ModelContainer) {
        add(key: IntentKey.modelContainer, dependency: modelContainer)
    }
}
