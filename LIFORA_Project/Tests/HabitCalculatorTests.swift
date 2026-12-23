import XCTest
@testable import LIFORA

final class HabitCalculatorTests: XCTestCase {
    private var cal: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Madrid")!
        return c
    }()
    private func d(_ y: Int, _ m: Int, _ day: Int) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: day))!
    }
    private var calc: HabitCalculator { HabitCalculator(calendar: cal) }

    func testStreakDailyConsecutive() {
        let done: Set = [d(2026,12,13), d(2026,12,14), d(2026,12,15)]
        XCTAssertEqual(calc.currentStreak(completed: done, weekdays: [], today: d(2026,12,15), startDate: d(2026,12,1)), 3)
    }
    func testPendingTodayDoesNotBreakStreak() {
        let done: Set = [d(2026,12,13), d(2026,12,14)]
        XCTAssertEqual(calc.currentStreak(completed: done, weekdays: [], today: d(2026,12,15), startDate: d(2026,12,1)), 2)
    }
    func testGapBreaksStreak() {
        let done: Set = [d(2026,12,12), d(2026,12,14), d(2026,12,15)]
        XCTAssertEqual(calc.currentStreak(completed: done, weekdays: [], today: d(2026,12,15), startDate: d(2026,12,1)), 2)
    }
    func testUnscheduledDaysDoNotBreakStreak() {
        // Lunes(2) y miércoles(4): 2026-12-14 lunes, 2026-12-16 miércoles
        let done: Set = [d(2026,12,14), d(2026,12,16)]
        XCTAssertEqual(calc.currentStreak(completed: done, weekdays: [2,4], today: d(2026,12,16), startDate: d(2026,12,1)), 2)
    }
    func testBestStreak() {
        let done: Set = [d(2026,12,1), d(2026,12,2), d(2026,12,3), d(2026,12,5)]
        XCTAssertEqual(calc.bestStreak(completed: done, weekdays: [], today: d(2026,12,6), startDate: d(2026,12,1)), 3)
    }
    func testCompletionRateNilWithoutEligibleDays() {
        XCTAssertNil(calc.completionRate(completed: [], weekdays: [2], today: d(2026,12,15), startDate: d(2026,12,15))) // martes
    }
    func testCompletionRate() {
        let done: Set = [d(2026,12,1), d(2026,12,2)]
        XCTAssertEqual(calc.completionRate(completed: done, weekdays: [], today: d(2026,12,4), startDate: d(2026,12,1))!, 0.5, accuracy: 0.001)
    }
    func testLeapYearDayExists() {
        let done: Set = [d(2028,2,28), d(2028,2,29), d(2028,3,1)]
        XCTAssertEqual(calc.currentStreak(completed: done, weekdays: [], today: d(2028,3,1), startDate: d(2028,2,1)), 3)
    }
}
