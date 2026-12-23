import SwiftUI

/// Einstellungen für die Erwachsenen: Name des Kindes, Szene und Wechsel. Alles gilt sofort.
struct SettingsView: View {
    @EnvironmentObject private var show: ThemeShow
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Greeting.nameKey) private var name = ""
    @FocusState private var focus: Field?

    private enum Field { case name, close }

    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 26) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Einstellungen").font(.system(size: 56, weight: .heavy, design: .rounded))
                    Spacer()
                    Text("Alles bleibt auf diesem Apple TV.")
                        .font(.system(size: 26, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.8))
                }
                nameField.focusSection()
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 24), count: 4), spacing: 24) {
                    ForEach(Theme.allCases) { theme in
                        Button { show.choose(.fixed(theme)) } label: { ThemePicture(theme: theme) }
                            .buttonStyle(TileStyle(isChosen: show.choice == .fixed(theme)))
                            .accessibilityLabel("Szene \(theme.title)")
                            .accessibilityAddTraits(show.choice == .fixed(theme) ? .isSelected : [])
                    }
                }
                .focusSection()
                HStack(spacing: 22) {
                    label("Automatisch")
                    option("Passend zum Datum", symbol: "calendar", isChosen: show.choice == .date) { show.choose(.date) }
                    option("Zufällig", symbol: "shuffle", isChosen: show.choice == .random) { show.choose(.random) }
                    option("Der Reihe nach", symbol: "repeat", isChosen: show.choice == .sequence) { show.choose(.sequence) }
                }
                .focusSection()
                HStack(spacing: 22) {
                    label("Wechsel alle")
                    ForEach(ThemeShow.steps, id: \.self) { step in
                        option("\(step)", isChosen: show.minutes == step) { show.change(every: step) }
                            .accessibilityLabel(step == 1 ? "Jede Minute" : "Alle \(step) Minuten")
                    }
                    Text("Minuten").font(.system(size: 29, weight: .semibold, design: .rounded))
                }
                .opacity(show.choice.changes ? 1 : 0.4)
                .disabled(!show.choice.changes)
                .focusSection()
                Button("Schließen") { dismiss() }
                    .buttonStyle(StageButtonStyle())
                    .focused($focus, equals: .close)
                    .frame(maxWidth: .infinity)
                    .focusSection()
            }
            .padding(.horizontal, 56).padding(.vertical, 36)
            .frame(width: 1360)
            .background(Color(hex: 0x1B2357), in: RoundedRectangle(cornerRadius: 56))
        }
        .defaultFocus($focus, .close)
    }

    private var nameField: some View {
        HStack(spacing: 28) {
            label("Name des Kindes")
            TextField("Name des Kindes", text: $name)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .focused($focus, equals: .name)
                .onSubmit { name = Greeting.cleaned(name) }
                .font(.system(size: 29, weight: .semibold, design: .rounded))
            Button("Löschen") {
                name = ""
                focus = .name   // der Knopf ist jetzt gesperrt und gibt den Fokus ab
            }
            .buttonStyle(OptionStyle(isChosen: false))
            .disabled(name.isEmpty)
        }
    }

    private func label(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 29, weight: .semibold, design: .rounded))
            .foregroundStyle(Color(hex: 0xFFD166))
            .frame(width: 250, alignment: .leading)
    }

    private func option(_ title: String, symbol: String? = nil, isChosen: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if let symbol { Image(systemName: symbol) }
                Text(title).monospacedDigit().frame(minWidth: 44)
            }
        }
        .buttonStyle(OptionStyle(isChosen: isChosen))
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }
}

/// Kleines Standbild einer Szene, wird nur einmal gezeichnet.
private struct ThemePicture: View {
    let theme: Theme
    /// Am schönsten: Silvester bei Nacht, Halloween in der Dämmerung, alles andere mittags
    private var date: Date {
        let (hour, minute) = theme == .newYear ? (23, 50) : theme == .halloween ? (17, 0) : (12, 0)
        return Schedule.calendar.date(from: DateComponents(year: 2026, month: 10, day: 31, hour: hour, minute: minute)) ?? .now
    }

    var body: some View {
        Canvas { context, size in
            var g = context
            let scale = size.width / 780   // Ausschnitt um Lumi und Tamba
            g.scaleBy(x: scale, y: scale)
            g.translateBy(x: -530, y: -(792 - size.height / scale))
            StageScene(pose: Pose(bass: 0.3, mid: 0.3, treble: 0.4, time: 10.2, theme: theme),
                       bands: Array(repeating: 0.5, count: AudioLevels.bandCount), date: date).draw(g)
        }
        .frame(height: 132)
        .overlay(alignment: .bottomLeading) {
            Text(theme.title)
                .font(.system(size: 25, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 14).padding(.vertical, 4)
                .background(Color(hex: 0x141A3C, opacity: 0.88), in: Capsule())
                .padding(9)
        }
    }
}

private struct TileStyle: ButtonStyle {
    let isChosen: Bool
    func makeBody(configuration: Configuration) -> some View { Face(configuration: configuration, isChosen: isChosen) }

    private struct Face: View {
        let configuration: Configuration
        let isChosen: Bool
        @Environment(\.isFocused) private var isFocused

        var body: some View {
            configuration.label
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .overlay {
                    RoundedRectangle(cornerRadius: 24)
                        .strokeBorder(isFocused ? Color(hex: 0xFFD45C) : .white.opacity(isChosen ? 1 : 0), lineWidth: isFocused ? 7 : 5)
                }
                .overlay(alignment: .topTrailing) {
                    if isChosen {
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 36, weight: .bold))
                            .foregroundStyle(Color(hex: 0x141A3C), Color(hex: 0xFFD45C)).padding(8)
                    }
                }
                .shadow(color: .black.opacity(isFocused ? 0.4 : 0), radius: 14, y: 8)
                .scaleEffect(configuration.isPressed ? 0.97 : (isFocused ? 1.06 : 1))
                .animation(.easeOut(duration: 0.15), value: isFocused)
        }
    }
}

private struct OptionStyle: ButtonStyle {
    let isChosen: Bool
    func makeBody(configuration: Configuration) -> some View { Face(configuration: configuration, isChosen: isChosen) }

    private struct Face: View {
        let configuration: Configuration
        let isChosen: Bool
        @Environment(\.isFocused) private var isFocused

        var body: some View {
            HStack(spacing: 10) {
                if isChosen { Image(systemName: "checkmark") }
                configuration.label
            }
            .font(.system(size: 29, weight: .bold, design: .rounded))
            .foregroundStyle(isFocused ? Color(hex: 0x141A3C) : .white)
            .padding(.horizontal, 24).padding(.vertical, 15)
            .background(isFocused ? Color(hex: 0xFFD45C) : Color(hex: 0x141A3C, opacity: 0.88), in: Capsule())
            .overlay { Capsule().strokeBorder(.white.opacity(isChosen && !isFocused ? 1 : 0), lineWidth: 4) }
            .scaleEffect(configuration.isPressed ? 0.96 : (isFocused ? 1.06 : 1))
            .animation(.easeOut(duration: 0.15), value: isFocused)
        }
    }
}
