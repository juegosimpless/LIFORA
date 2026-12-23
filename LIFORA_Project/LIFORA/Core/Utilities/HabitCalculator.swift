import Foundation

/// Lógica pura y determinista (calendario inyectable) para rachas y cumplimiento.
/// `completed` debe contener fechas normalizadas a startOfDay.
struct HabitCalculator {
    var calendar: Calendar = .current

    func day(_ d: Date) -> Date { calendar.startOfDay(for: d) }
    private func prev(_ d: Date) -> Date { calendar.date(byAdding: .day, value: -1, to: d)! }
    private func next(_ d: Date) -> Date { calendar.date(byAdding: .day, value: 1, to: d)! }

    func isScheduled(_ d: Date, weekdays: Set<Int>) -> Bool {
        weekdays.isEmpty || weekdays.contains(calendar.component(.weekday, from: d))
    }

    /// Los días no programados no rompen la racha. Si hoy está pendiente, la racha no se rompe todavía.
    func currentStreak(completed: Set<Date>, weekdays: Set<Int>, today: Date, startDate: Date) -> Int {
        var d = day(today); let start = day(startDate)
        if isScheduled(d, weekdays: weekdays) && !completed.contains(d) { d = prev(d) }
        var count = 0
        while d >= start {
            if isScheduled(d, weekdays: weekdays) {
                if completed.contains(d) { count += 1 } else { break }
            }
            d = prev(d)
        }
        return count
    }

    func bestStreak(completed: Set<Date>, weekdays: Set<Int>, today: Date, startDate: Date) -> Int {
        var d = day(startDate); let end = day(today)
        var best = 0, run = 0
        while d <= end {
            if isScheduled(d, weekdays: weekdays) {
                if completed.contains(d) { run += 1; best = max(best, run) }
                else if d < end { run = 0 }   // hoy pendiente no corta
            }
            d = next(d)
        }
        return best
    }

    /// Cumplimiento sobre días programados (excluye hoy si está pendiente). nil si no hay días elegibles.
    func completionRate(completed: Set<Date>, weekdays: Set<Int>, today: Date, startDate: Date) -> Double? {
        var d = day(startDate); let end = day(today)
        var scheduled = 0, done = 0
        while d <= end {
            if isScheduled(d, weekdays: weekdays) {
                if completed.contains(d) { scheduled += 1; done += 1 }
                else if d < end { scheduled += 1 }
            }
            d = next(d)
        }
        return scheduled == 0 ? nil : Double(done) / Double(scheduled)
    }
}
