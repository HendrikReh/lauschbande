import SwiftUI

/// Bestimmt, welche Szene gerade läuft, und wechselt sie nach der eingestellten Zeit.
/// Die Einstellungen liegen nur auf diesem Apple TV.
@MainActor final class ThemeShow: ObservableObject {
    static let steps = [1, 5, 15, 30, 60]
    static let fadeSeconds = 1.8
    private static let choiceKey = "ThemeChoice", minutesKey = "ThemeMinutes", lastKey = "ThemeLast"

    @Published private(set) var choice: ThemeChoice
    @Published private(set) var minutes: Int
    @Published private(set) var current: Theme
    /// Solange übergeblendet wird: die Szene davor.
    @Published private(set) var previous: Theme?
    private var changedAt = Date.distantPast
    private var timer: Task<Void, Never>?

    /// Zum Testen: Startargument `-ThemeAfter 5` wechselt alle fünf Sekunden.
    /// Beim Datum genügt ein Blick pro Minute, damit die Szene kurz nach Mitternacht wechselt.
    private var seconds: Double {
        if choice == .date { return 60 }
        let test = UserDefaults.standard.double(forKey: "ThemeAfter")
        return test > 0 ? test : Double(minutes) * 60
    }

    init() {
        let store = UserDefaults.standard
        let choice = ThemeChoice(stored: store.string(forKey: Self.choiceKey))
        let minutes = store.integer(forKey: Self.minutesKey)
        self.choice = choice
        self.minutes = Self.steps.contains(minutes) ? minutes : 15
        // Beim Start gleich weiter, sonst käme bei kurzen Besuchen immer dieselbe Szene.
        current = choice.next(after: store.string(forKey: Self.lastKey).flatMap(Theme.init))
        store.set(current.rawValue, forKey: Self.lastKey)
        restart()
    }

    func choose(_ new: ThemeChoice) {
        guard new != choice else { return }
        choice = new
        UserDefaults.standard.set(new.stored, forKey: Self.choiceKey)
        show(new.next(after: current))
        restart()
    }

    func change(every new: Int) {
        minutes = new
        UserDefaults.standard.set(new, forKey: Self.minutesKey)
        restart()
    }

    /// 0…1, bei 1 ist nur noch die neue Szene zu sehen.
    func fade(at date: Date) -> Double {
        let f = min(1, max(0, date.timeIntervalSince(changedAt) / Self.fadeSeconds))
        return f * f * (3 - 2 * f)
    }

    private func show(_ theme: Theme) {
        guard theme != current else { return }
        previous = current
        current = theme
        let now = Date()
        changedAt = now
        UserDefaults.standard.set(theme.rawValue, forKey: Self.lastKey)
        Task {
            try? await Task.sleep(for: .seconds(Self.fadeSeconds + 0.1))
            if changedAt == now { previous = nil }
        }
    }

    private func restart() {
        timer?.cancel()
        guard choice.changes || choice == .date else { return }
        timer = Task { [weak self] in
            while let wait = self?.seconds {
                try? await Task.sleep(for: .seconds(wait))
                guard !Task.isCancelled, let self else { return }
                show(choice.next(after: current))
            }
        }
    }
}
