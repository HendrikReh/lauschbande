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

/// Info-Dialog für die Erwachsenen: Version, Git-Commit, Copyright und Technik.
struct InfoView: View {
    @EnvironmentObject private var player: RadioPlayer
    @Environment(\.dismiss) private var dismiss
    @State private var showsPrivacy = false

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
            Group {
                if showsPrivacy {
                    PrivacyText { showsPrivacy = false }
                } else {
                    details
                }
            }
            .padding(56)
            .frame(width: 1240)
            .background(Color(hex: 0x1B2357), in: RoundedRectangle(cornerRadius: 56))
        }
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 30) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Lauschbande").font(.system(size: 60, weight: .heavy, design: .rounded))
                Text(AppInfo.copyright).font(.system(size: 30, weight: .bold, design: .rounded))
                Text("Ein privates Projekt, kein Angebot des WDR. Das MausRadio ist ein Programm des WDR.")
                    .font(.system(size: 26, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.8))
            }
            Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 36, verticalSpacing: 14) {
                row("Version", AppInfo.version)
                row("Git-Commit", AppInfo.commit)
                row("Quellcode", "github.com/HendrikReh/lauschbande")
                Divider().overlay(.white.opacity(0.3)).padding(.vertical, 6)
                row("Ton", sound)
                row("Programm", "ARD-Programm-API und kinder.wdr.de")
                row("Gerät", AppInfo.device)
                row("Gebaut mit", AppInfo.sdk)
                row("Technik", "SwiftUI, Canvas, AVAudioEngine")
                row("App-ID", AppInfo.bundleID)
            }
            HStack(spacing: 32) {
                Button("Schließen") { dismiss() }
                Button("Datenschutz") { showsPrivacy = true }
            }
            .buttonStyle(StageButtonStyle())
            .frame(maxWidth: .infinity)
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

/// Der Datenschutztext aus `Datenschutz.txt`. Derselbe Text gehört in App Store Connect ins Feld für Apple TV.
/// Absätze sind durch Leerzeilen getrennt, die erste Zeile ist jeweils die Überschrift.
private struct PrivacyText: View {
    let goBack: () -> Void

    private static let blocks: [[String]] = {
        guard let url = Bundle.main.url(forResource: "Datenschutz", withExtension: "txt"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        return text.components(separatedBy: "\n\n").map { $0.split(separator: "\n").map(String.init) }
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Datenschutz").font(.system(size: 56, weight: .heavy, design: .rounded))
            ForEach(Self.blocks, id: \.self) { block in
                VStack(alignment: .leading, spacing: 2) {
                    if block.count > 1 {
                        Text(block[0]).font(.system(size: 27, weight: .bold, design: .rounded)).foregroundStyle(Color(hex: 0xFFD166))
                    }
                    Text(block.dropFirst(block.count > 1 ? 1 : 0).joined(separator: "\n"))
                        .font(.system(size: 26, weight: .medium, design: .rounded))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
            Button("Zurück", action: goBack)
                .buttonStyle(StageButtonStyle())
                .frame(maxWidth: .infinity)
        }
        .onExitCommand(perform: goBack)
    }
}
