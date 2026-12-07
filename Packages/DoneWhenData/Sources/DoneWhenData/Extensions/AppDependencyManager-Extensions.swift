import AppIntents
import SwiftData
import WidgetKit

public extension AppDependencyManager {
    func set(_ modelContainer: ModelContainer) {
        add(key: IntentKey.modelContainer, dependency: modelContainer)
    }
}
