import SwiftUI

/// Angaben zum laufenden Build. `BuildInfo.plist` schreibt der Build-Schritt „Git-Commit eintragen“.
enum AppInfo {
    static let version = "\(string("CFBundleShortVersionString")) (\(string("CFBundleVersion")))"
    static let copyright = string("NSHumanReadableCopyright")
    static let bundleID = Bundle.main.bundleIdentifier ?? unknown
    static let sdk = "tvOS-SDK \(string("DTPlatformVersion")), läuft ab tvOS \(string("MinimumOSVersion"))"

    /// Zum Beispiel „120fc91 vom 23.12.2026“. Ohne Git (etwa aus einem ZIP gebaut): „unbekannt“.
    static let commit: String = {
        guard let url = Bundle.main.url(forResource: "BuildInfo", withExtension: "plist"),
              let info = NSDictionary(contentsOf: url) as? [String: String],
              let commit = info["GitCommit"], !commit.isEmpty else { return unknown }
        let changed = info["GitChanged"] == "ja" ? ", mit lokalen Änderungen" : ""
        return "\(commit) vom \(info["GitDate"] ?? "?")\(changed)"
    }()

    @MainActor static var device: String {
        var system = utsname()
        uname(&system)
        let machine = withUnsafeBytes(of: &system.machine) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
        let simulated = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"].map { "\($0), Simulator" }
        return "Apple TV (\(simulated ?? machine)) mit tvOS \(UIDevice.current.systemVersion)"
    }

    private static let unknown = "unbekannt"
    private static func string(_ key: String) -> String {
        Bundle.main.object(forInfoDictionaryKey: key) as? String ?? unknown
    }
}

/// Info-Dialog für die Erwachsenen: Name des Kindes, Version, Git-Commit, Copyright und Technik.
struct InfoView: View {
    @EnvironmentObject private var player: RadioPlayer
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Greeting.nameKey) private var name = ""
    @FocusState private var focus: Field?

    private enum Field { case name, close }

    private var sound: String {
        switch player.state {
        case .stopped: "Pause"
        case .connecting: "verbindet …"
        case .offline: "keine Verbindung"
        case .playing: player.usesFallback ? "HLS-Ersatzstream des WDR" : "MP3-Livestream des WDR, 128 kbit/s"
        }
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Lauschbande").font(.system(size: 60, weight: .heavy, design: .rounded))
                    Text(AppInfo.copyright).font(.system(size: 30, weight: .bold, design: .rounded))
                    Text("Ein privates Projekt, kein Angebot des WDR. Das MausRadio ist ein Programm des WDR.")
                        .font(.system(size: 26, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.8))
                }
                nameField
                Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 36, verticalSpacing: 10) {
                    row("Version", AppInfo.version)
                    row("Git-Commit", AppInfo.commit)
                    row("Quellcode", "github.com/HendrikReh/lauschbande")
                    Divider().overlay(.white.opacity(0.3)).padding(.vertical, 4)
                    row("Ton", sound)
                    row("Programm", "ARD-Programm-API und kinder.wdr.de")
                    row("Gerät", AppInfo.device)
                    row("Gebaut mit", AppInfo.sdk)
                    row("Technik", "SwiftUI, Canvas, AVAudioEngine")
                    row("App-ID", AppInfo.bundleID)
                }
                Button("Schließen") { dismiss() }
                    .buttonStyle(StageButtonStyle())
                    .focused($focus, equals: .close)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 56).padding(.vertical, 40)
            .frame(width: 1240)
            .background(Color(hex: 0x1B2357), in: RoundedRectangle(cornerRadius: 56))
        }
        .defaultFocus($focus, .close)
    }

    private var nameField: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 28) {
                Text("Name des Kindes").foregroundStyle(Color(hex: 0xFFD166))
                TextField("Name des Kindes", text: $name)
                    .textInputAutocapitalization(.words)
                    .autocorrectionDisabled()
                    .focused($focus, equals: .name)
                    .onSubmit { name = Greeting.cleaned(name) }
                Button("Löschen") {
                    name = ""
                    focus = .name   // der Knopf ist jetzt gesperrt und gibt den Fokus ab
                }
                .buttonStyle(StageButtonStyle())
                .disabled(name.isEmpty)
            }
            .font(.system(size: 29, weight: .semibold, design: .rounded))
            Text("Damit begrüßt die App dein Kind. Der Name bleibt auf diesem Apple TV.")
                .font(.system(size: 26, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.8))
        }
    }

    private func row(_ name: String, _ value: String) -> some View {
        GridRow {
            Text(name).foregroundStyle(Color(hex: 0xFFD166))
            Text(value).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7)
        }
        .font(.system(size: 29, weight: .semibold, design: .rounded))
        .accessibilityElement(children: .combine)
    }
}
