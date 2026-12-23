import Foundation
import SwiftData

enum TaskPriority: Int, CaseIterable, Identifiable {
    case none, low, medium, high, urgent
    var id: Int { rawValue }
    var title: LocalizedStringResource {
        switch self {
        case .none: "Sin prioridad"
        case .low: "Baja"
        case .medium: "Media"
        case .high: "Alta"
        case .urgent: "Urgente"
        }
    }
}

@Model final class TaskItem {
    var id: UUID = UUID()
    var title: String
    var notes: String = ""
    var dueDate: Date?
    var priorityRaw: Int = TaskPriority.none.rawValue
    var createdAt: Date = Date()
    var completedAt: Date?
    var isArchived: Bool = false
    var priority: TaskPriority {
        get { TaskPriority(rawValue: priorityRaw) ?? .none }
        set { priorityRaw = newValue.rawValue }
    }
    var isCompleted: Bool { completedAt != nil }
    init(title: String, dueDate: Date? = nil, priority: TaskPriority = .none) {
        self.title = title; self.dueDate = dueDate; self.priorityRaw = priority.rawValue
    }
}

@Model final class Habit {
    var id: UUID = UUID()
    var name: String
    var icon: String = "checkmark.circle"
    var startDate: Date
    /// Weekday según Calendar (1 = domingo). Vacío = todos los días.
    var weekdays: [Int] = []
    var isPaused: Bool = false
    var isArchived: Bool = false
    @Relationship(deleteRule: .cascade, inverse: \HabitLog.habit) var logs: [HabitLog] = []
    init(name: String, icon: String = "checkmark.circle", startDate: Date = Date(), weekdays: [Int] = []) {
        self.name = name; self.icon = icon; self.startDate = startDate; self.weekdays = weekdays
    }
}

@Model final class HabitLog {
    var id: UUID = UUID()
    var day: Date            // siempre startOfDay
    var habit: Habit?
    init(day: Date, habit: Habit) { self.day = day; self.habit = habit }
}

@Model final class FocusSession {
    var id: UUID = UUID()
    var startedAt: Date
    var seconds: Int
    var taskTitle: String?
    init(startedAt: Date, seconds: Int, taskTitle: String? = nil) {
        self.startedAt = startedAt; self.seconds = seconds; self.taskTitle = taskTitle
    }
}
