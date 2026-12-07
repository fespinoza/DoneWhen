@testable import DoneWhenData
import Foundation
import Testing

struct EventLikelihoodTests {
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    var now: Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: 6, hour: 12))!
    }

    func daysAgo(_ days: Int, hour: Int = 9) -> Date {
        let base = calendar.date(byAdding: .day, value: -days, to: now)!
        return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: base)!
    }

    /// Four occurrences, every `interval` days, the latest `lastDaysAgo` days ago.
    func pattern(interval: Int, lastDaysAgo: Int, count: Int = 4) -> [Date] {
        (0 ..< count).map { daysAgo(lastDaysAgo + $0 * interval) }
    }

    func tier(_ dates: [Date]) -> Int {
        Int(EventLikelihood.score(occurrenceDates: dates, now: now, calendar: calendar))
    }

    @Test func noOccurrencesScoresZero() {
        #expect(EventLikelihood.score(occurrenceDates: [], now: now, calendar: calendar) == 0)
    }

    @Test func singleOccurrenceScoresOne() {
        #expect(tier([daysAgo(60)]) == 1)
        #expect(tier([daysAgo(1)]) == 1)
    }

    @Test func recentWeeklyScoresTwo() {
        #expect(tier(pattern(interval: 7, lastDaysAgo: 2)) == 2)
    }

    @Test func approachingWeeklyScoresThree() {
        #expect(tier(pattern(interval: 7, lastDaysAgo: 5)) == 3)
    }

    @Test(arguments: [6, 7, 9, 21])
    func dueOrOverdueWeeklyScoresFour(lastDaysAgo: Int) {
        #expect(tier(pattern(interval: 7, lastDaysAgo: lastDaysAgo)) == 4)
    }

    @Test func abandonedWeeklyScoresOne() {
        #expect(tier(pattern(interval: 7, lastDaysAgo: 30)) == 1)
    }

    @Test func moreOverdueRanksHigherWithinTier() {
        let onTime = EventLikelihood.score(occurrenceDates: pattern(interval: 7, lastDaysAgo: 7), now: now, calendar: calendar)
        let overdue = EventLikelihood.score(occurrenceDates: pattern(interval: 7, lastDaysAgo: 10), now: now, calendar: calendar)
        #expect(Int(onTime) == 4)
        #expect(Int(overdue) == 4)
        #expect(overdue > onTime)
    }

    @Test func moreOccurrencesBreakEqualRatioTies() {
        let few = EventLikelihood.score(occurrenceDates: pattern(interval: 7, lastDaysAgo: 7, count: 2), now: now, calendar: calendar)
        let many = EventLikelihood.score(occurrenceDates: pattern(interval: 7, lastDaysAgo: 7, count: 6), now: now, calendar: calendar)
        #expect(many > few)
    }

    @Test func sameDayOccurrencesAreCollapsed() {
        // Two entries on the same day count as one occurrence.
        #expect(tier([daysAgo(3, hour: 8), daysAgo(3, hour: 20)]) == 1)
        // Duplicates don't shrink the average interval.
        var dates = pattern(interval: 7, lastDaysAgo: 6)
        dates.append(daysAgo(6, hour: 22))
        #expect(tier(dates) == 4)
    }
}
