import SwiftUI
import SwiftData

@main
struct LiforaApp: App {
    var body: some Scene {
        WindowGroup { RootTabView() }
            .modelContainer(for: [TaskItem.self, Habit.self, HabitLog.self, FocusSession.self])
    }
}
