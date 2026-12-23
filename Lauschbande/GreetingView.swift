import SwiftUI

enum Greeting {
    /// Unter diesem Schlüssel legen die Einstellungen den Namen ab, nur auf diesem Apple TV.
    static let nameKey = "ChildName"

    static var text: String {
        let name = cleaned(UserDefaults.standard.string(forKey: nameKey) ?? "")
        return name.isEmpty ? "Hallo!" : "Hallo, \(name)!"
    }

    static func cleaned(_ name: String) -> String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    static let seconds = 6.0
}

/// Begrüßung beim Öffnen der App.
struct GreetingView: View {
    private let rainbow = [0xFF7088, 0xFFB057, 0xFFE05C, 0x5FE0A0, 0x5CCBF7, 0xB99BFF].map { Color(hex: UInt32($0)) }

    var body: some View {
        let text = Greeting.text
        VStack(spacing: 6) {
            Text(text)
                // Lange Namen kleiner, damit zwei Zeilen die Figuren nicht verdecken.
                .font(.system(size: text.count > 20 ? 72 : 104, weight: .heavy, design: .rounded))
                .foregroundStyle(LinearGradient(colors: rainbow, startPoint: .leading, endPoint: .trailing))
                .lineLimit(2).minimumScaleFactor(0.5).multilineTextAlignment(.center)
            Text("Schön, dass du da bist.")
                .font(.system(size: 38, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 64).padding(.vertical, 32)
        .background(Color(hex: 0x141A3C, opacity: 0.93), in: RoundedRectangle(cornerRadius: 56))
        .overlay(alignment: .topLeading) { star(54).offset(x: -18, y: -22) }
        .overlay(alignment: .bottomTrailing) { star(42).offset(x: 14, y: 16) }
        .accessibilityElement(children: .combine)
    }

    private func star(_ size: Double) -> some View {
        Image(systemName: "star.fill").font(.system(size: size)).foregroundStyle(Color(hex: 0xFFD45C))
    }
}
