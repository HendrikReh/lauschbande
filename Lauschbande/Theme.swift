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
}

/// Was die Erwachsenen einstellen: eine feste Szene oder ein Wechsel.
enum ThemeChoice: Equatable {
    case fixed(Theme), random, sequence

    init(stored: String?) {
        switch stored {
        case "random": self = .random
        case "sequence": self = .sequence
        default: self = .fixed(stored.flatMap(Theme.init) ?? .winter)
        }
    }

    var stored: String {
        switch self {
        case .fixed(let theme): theme.rawValue
        case .random: "random"
        case .sequence: "sequence"
        }
    }

    var changes: Bool { self == .random || self == .sequence }

    /// Die nächste Szene. Beim Wechsel nie zweimal hintereinander dieselbe.
    func next(after last: Theme?) -> Theme {
        let all = Theme.allCases
        switch self {
        case .fixed(let theme): return theme
        case .random: return all.filter { $0 != last }.randomElement()!
        case .sequence:
            guard let last, let i = all.firstIndex(of: last) else { return all[0] }
            return all[(i + 1) % all.count]
        }
    }
}
