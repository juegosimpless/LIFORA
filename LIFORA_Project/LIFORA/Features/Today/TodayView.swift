import SwiftUI
import SwiftData

struct TodayView: View {
    @Query(filter: #Predicate<Habit> { !$0.isArchived && !$0.isPaused }) private var habits: [Habit]
    @Query(filter: #Predicate<TaskItem> { !$0.isArchived }) private var tasks: [TaskItem]
    @Query private var sessions: [FocusSession]
    private let cal = Calendar.current

    private var todayTasks: [TaskItem] {
        tasks.filter { $0.dueDate.map { cal.isDateInToday($0) } ?? false }
    }
    private var todayHabits: [Habit] {
        let calc = HabitCalculator(); let t = Date()
        return habits.filter { calc.isScheduled(t, weekdays: Set($0.weekdays)) && cal.startOfDay(for: $0.startDate) <= t }
    }
    private func done(_ h: Habit) -> Bool { h.logs.contains { cal.isDateInToday($0.day) } }

    private var progress: Double? {
        let total = todayTasks.count + todayHabits.count
        guard total > 0 else { return nil }   // sin división por cero
        let d = todayTasks.filter(\.isCompleted).count + todayHabits.filter(done).count
        return Double(d) / Double(total)
    }
    private var focusMinutes: Int {
        sessions.filter { cal.isDateInToday($0.startedAt) }.reduce(0) { $0 + $1.seconds } / 60
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.spacing) {
                Card {
                    if let p = progress {
                        ProgressRing(progress: p).frame(width: 140, height: 140).frame(maxWidth: .infinity)
                    } else {
                        ContentUnavailableView("Tu día está despejado",
                            systemImage: "sparkles",
                            description: Text("Añade una tarea o un hábito para empezar a organizarte."))
                    }
                }
                Card {
                    Text("Resumen").font(.headline)
                    Text("Tareas: \(todayTasks.filter(\.isCompleted).count)/\(todayTasks.count)")
                    Text("Hábitos: \(todayHabits.filter(done).count)/\(todayHabits.count)")
                    Text("Concentración: \(focusMinutes) min")
                }
            }.padding()
        }
        .navigationTitle(Text(Date(), format: .dateTime.weekday(.wide).day().month(.wide)))
    }
}
