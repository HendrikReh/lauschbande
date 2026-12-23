import Foundation

/// Die Szenen der Lauschbande, in der Reihenfolge des Jahres.
enum Theme: String, CaseIterable, Identifiable {
    case winter, spring, easter, summer, autumn, halloween, christmas, newYear

    var id: String { rawValue }

    var title: String {
        switch self {
        case .winter: "Winter"
        case .spring: "Frühling"
        case .easter: "Ostern"
        case .summer: "Sommer"
        case .autumn: "Herbst"
        case .halloween: "Halloween"
        case .christmas: "Weihnachten"
        case .newYear: "Silvester"
        }
    }

    var hasSnow: Bool { [.winter, .christmas, .newYear].contains(self) }

    /// Die Szene, die zum Tag passt: erst die Feste, sonst die Jahreszeit.
    static func matching(_ date: Date) -> Theme {
        let calendar = Schedule.calendar
        let day = calendar.dateComponents([.year, .month, .day], from: date)
        guard let year = day.year, let month = day.month, let number = day.day else { return .winter }
        switch (month, number) {
        case (12, 31), (1, 1): return .newYear
        case (12, _): return .christmas
        case (10, 25...31): return .halloween
        default: break
        }
        // Palmsonntag bis Ostermontag
        if let easter = calendar.date(from: easterSunday(year)),
           let days = calendar.dateComponents([.day], from: easter, to: calendar.startOfDay(for: date)).day,
           (-7...1).contains(days) { return .easter }
        switch month {
        case 3...5: return .spring
        case 6...8: return .summer
        case 9...11: return .autumn
        default: return .winter
        }
    }

    /// Ostersonntag im gregorianischen Kalender (Verfahren von Meeus, Jones und Butcher)
    static func easterSunday(_ year: Int) -> DateComponents {
        let a = year % 19, b = year / 100, c = year % 100
        let h = (19 * a + b - b / 4 - (b - (b + 8) / 25 + 1) / 3 + 15) % 30
        let l = (32 + 2 * (b % 4) + 2 * (c / 4) - h - c % 4) % 7
        let n = h + l - 7 * ((a + 11 * h + 22 * l) / 451) + 114
        return DateComponents(year: year, month: n / 31, day: n % 31 + 1)
    }
}

/// Was die Erwachsenen einstellen: eine feste Szene, passend zum Datum oder ein Wechsel.
enum ThemeChoice: Equatable {
    case fixed(Theme), date, random, sequence

    /// Solange niemand etwas einstellt, passt die Szene zum Datum.
    init(stored: String?) {
        switch stored {
        case "random": self = .random
        case "sequence": self = .sequence
        default: self = stored.flatMap(Theme.init).map(Self.fixed) ?? .date
        }
    }

    var stored: String {
        switch self {
        case .fixed(let theme): theme.rawValue
        case .date: "date"
        case .random: "random"
        case .sequence: "sequence"
        }
    }

    /// Wechselt nach der eingestellten Zahl von Minuten.
    var changes: Bool { self == .random || self == .sequence }

    /// Die nächste Szene. Beim Wechsel nie zweimal hintereinander dieselbe.
    func next(after last: Theme?) -> Theme {
        let all = Theme.allCases
        switch self {
        case .fixed(let theme): return theme
        case .date: return .matching(Daylight.stageDate(.now))
        case .random: return all.filter { $0 != last }.randomElement()!
        case .sequence:
            guard let last, let i = all.firstIndex(of: last) else { return all[0] }
            return all[(i + 1) % all.count]
        }
    }
}
