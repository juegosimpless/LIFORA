import SwiftUI
import SwiftData

struct HabitsView: View {
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.startDate) private var habits: [Habit]
    @State private var showNew = false
    private let calc = HabitCalculator()

    private func completedDays(_ h: Habit) -> Set<Date> { Set(h.logs.map { calc.day($0.day) }) }
    private func toggleToday(_ h: Habit) {
        let today = calc.day(Date())
        if let log = h.logs.first(where: { calc.day($0.day) == today }) { context.delete(log) }
        else { context.insert(HabitLog(day: today, habit: h)) }
    }

    var body: some View {
        List {
            ForEach(habits) { h in
                let done = completedDays(h)
                let streak = calc.currentStreak(completed: done, weekdays: Set(h.weekdays), today: Date(), startDate: h.startDate)
                HStack {
                    Image(systemName: h.icon).foregroundStyle(Theme.primary)
                    VStack(alignment: .leading) {
                        Text(h.name)
                        Text("Racha: \(streak)").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button { toggleToday(h) } label: {
                        Image(systemName: done.contains(calc.day(Date())) ? "checkmark.circle.fill" : "circle")
                            .font(.title2).foregroundStyle(Theme.success)
                    }.buttonStyle(.plain)
                    .accessibilityLabel(Text("Registrar hoy: \(h.name)"))
                }
                .swipeActions {
                    Button(role: .destructive) { context.delete(h) } label: { Label("Eliminar", systemImage: "trash") }
                    Button { h.isPaused.toggle() } label: { Label(h.isPaused ? "Reanudar" : "Pausar", systemImage: "pause") }.tint(Theme.warning)
                }
            }
        }
        .overlay {
            if habits.isEmpty {
                ContentUnavailableView("Sin hábitos", systemImage: "flame",
                    description: Text("Los pequeños cambios construyen grandes resultados. Crea tu primer hábito."))
            }
        }
        .navigationTitle("Hábitos")
        .toolbar { Button { showNew = true } label: { Image(systemName: "plus") }.accessibilityLabel(Text("Nuevo hábito")) }
        .sheet(isPresented: $showNew) { NewHabitSheet() }
    }
}

struct NewHabitSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var days: Set<Int> = []
    private let cal = Calendar.current

    var body: some View {
        NavigationStack {
            Form {
                TextField("Nombre", text: $name)
                Section("Días (vacío = todos)") {
                    ForEach(1...7, id: \.self) { i in
                        let idx = (cal.firstWeekday - 1 + i - 1) % 7 + 1
                        Toggle(cal.weekdaySymbols[idx - 1].capitalized, isOn: Binding(
                            get: { days.contains(idx) },
                            set: { if $0 { days.insert(idx) } else { days.remove(idx) } }))
                    }
                }
            }
            .navigationTitle("Nuevo hábito")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        context.insert(Habit(name: name.trimmingCharacters(in: .whitespaces),
                                             startDate: cal.startOfDay(for: Date()), weekdays: days.sorted()))
                        dismiss()
                    }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
