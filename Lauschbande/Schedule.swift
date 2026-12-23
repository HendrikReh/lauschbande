import Foundation

/// Regulärer Wochenplan, abgelesen vom "MausRadio Stundenplan" auf wdrmaus.de/hoeren
/// (Stand 23.12.2026). Der WDR veröffentlicht ihn nur als Bild, deshalb steht er hier fest.
/// Für die nächsten Stunden hat LiveSchedule Vorrang. Wenn sich der Plan ändert: nur `rules` anpassen.
struct ScheduleEntry: Identifiable, Equatable {
    let start: Date
    var end: Date?
    let title: String
    let detail: String
    let symbol: String
    var id: String { "\(start.timeIntervalSince1970)-\(title)" }
}

enum Schedule {
    static let timeZone = TimeZone(identifier: "Europe/Berlin")!

    static var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = timeZone
        c.locale = Locale(identifier: "de_DE")
        return c
    }

    private struct Rule {
        let weekdays: Set<Int>   // Calendar: 1 = Sonntag … 7 = Samstag
        let hours: [Int]
        let title: String
        let detail: String
        let symbol: String
    }

    private static let rules: [Rule] = [
        Rule(weekdays: [2, 3, 4, 5, 6], hours: [6], title: "Die Maus am Morgen",
             detail: "Live bis 8 Uhr", symbol: "sunrise.fill"),
        Rule(weekdays: Set(1...7), hours: [9, 12, 20], title: "CheckPod",
             detail: "Mit Checker Tobi", symbol: "magnifyingglass"),
        // Am Wochenende laufen um 16 Uhr die beiden Sondersendungen.
        Rule(weekdays: [2, 3, 4, 5, 6], hours: [16], title: "CheckPod",
             detail: "Mit Checker Tobi", symbol: "magnifyingglass"),
        Rule(weekdays: [7], hours: [13], title: "Alle gegen Nico",
             detail: "Das Quiz", symbol: "crown.fill"),
        Rule(weekdays: [7], hours: [16], title: "Anna und die wilden Tiere",
             detail: "Tiergeschichten", symbol: "pawprint.fill"),
        Rule(weekdays: [1], hours: [16], title: "Quatsch & Weisheit",
             detail: "Kinder denken nach", symbol: "lightbulb.fill"),
    ]

    static func entries(on day: Date) -> [ScheduleEntry] {
        let cal = calendar
        let weekday = cal.component(.weekday, from: day)
        return rules
            .filter { $0.weekdays.contains(weekday) }
            .flatMap { rule in
                rule.hours.compactMap { hour in
                    cal.date(bySettingHour: hour, minute: 0, second: 0, of: day).map {
                        ScheduleEntry(start: $0, title: rule.title, detail: rule.detail, symbol: rule.symbol)
                    }
                }
            }
            .sorted { $0.start < $1.start }
    }

    static func days(from now: Date) -> [Date] {
        let start = calendar.startOfDay(for: now)
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    static func timeText(_ date: Date) -> String { format(date, "HH:mm") }

    static func dayText(_ date: Date, now: Date) -> String {
        if calendar.isDate(date, inSameDayAs: now) { return "Heute" }
        if let t = calendar.date(byAdding: .day, value: 1, to: now), calendar.isDate(date, inSameDayAs: t) {
            return "Morgen"
        }
        return format(date, "EEEE")
    }

    static func format(_ date: Date, _ pattern: String) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "de_DE")
        f.timeZone = timeZone
        f.dateFormat = pattern
        return f.string(from: date)
    }
}
