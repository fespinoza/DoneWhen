import Foundation

/// Ranks events by how likely they are to happen soon, based on their occurrence history.
///
/// Tiers (integer part of the score):
/// - 0: never happened
/// - 1: happened once, or the pattern looks abandoned (`daysSince > 3 × avg`)
/// - 2: happened recently, next one not due yet (`daysSince < avg − 2`)
/// - 3: approaching (`avg − 2 ≤ daysSince < avg − 1`)
/// - 4: due or overdue (`avg − 1 ≤ daysSince ≤ 3 × avg`)
///
/// The fractional part (always < 1) breaks ties: higher `daysSince / avg` first, then more occurrences.
public enum EventLikelihood {
    static let staleFactor: Double = 3

    public static func score(
        occurrenceDates: [Date],
        now: Date,
        calendar: Calendar = .current
    ) -> Double {
        let days = Set(occurrenceDates.map { calendar.startOfDay(for: $0) }).sorted()
        guard let first = days.first, let last = days.last else { return 0 }

        let today = calendar.startOfDay(for: now)
        let daysSince = Double(max(0, dayCount(from: last, to: today, calendar: calendar)))
        let count = days.count
        let countFraction = Double(min(count, 99)) / 10_000

        guard count >= 2 else {
            return 1 + countFraction
        }

        let span = Double(dayCount(from: first, to: last, calendar: calendar))
        let average = max(1, span / Double(count - 1))
        let ratio = daysSince / average

        let tier: Int
        if daysSince > staleFactor * average {
            tier = 1
        } else if daysSince >= average - 1 {
            tier = 4
        } else if daysSince >= average - 2 {
            tier = 3
        } else {
            tier = 2
        }

        let ratioFraction = 0.98 * ratio / (ratio + 1)
        return Double(tier) + ratioFraction + countFraction
    }

    public static func mostLikely(
        _ events: [Event],
        limit: Int = 3,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> [Event] {
        events
            .map { event in
                (event, score(occurrenceDates: event.occurrences?.map(\.date) ?? [], now: now, calendar: calendar))
            }
            .sorted { $0.1 > $1.1 }
            .prefix(limit)
            .map(\.0)
    }

    private static func dayCount(from start: Date, to end: Date, calendar: Calendar) -> Int {
        calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }
}
