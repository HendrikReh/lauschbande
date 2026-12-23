import SwiftUI

/// Weg der kleinen Katze: Einmal pro Minute tapst sie durchs Bild, setzt sich hin und schaut heraus.
/// Beim nächsten Mal kommt sie von der anderen Seite.
struct CatWalk {
    static let cycle = 61.0, delay = 20.0, speed = 125.0
    private static let start = -130.0, end = 2050.0, seat = 510.0
    private static let brake = 0.8, rest = 5.0
    /// Sekunden bis zum Bremsen, sodass sie genau an ihrem Platz steht
    private static let running = (seat - start) / speed - brake / 2

    let distance, sit: Double
    let toLeft, isVisible: Bool
    private let now: Double

    init(at time: Double) {
        toLeft = !Int(time / Self.cycle).isMultiple(of: 2)
        now = time.truncatingRemainder(dividingBy: Self.cycle) - Self.delay
        let braking = min(max(now - Self.running, 0), Self.brake)
        let going = max(0, now - Self.running - Self.brake - Self.rest), starting = min(going, Self.brake)
        distance = Self.speed * (min(max(now, 0), Self.running) + braking - braking * braking / (2 * Self.brake)
                                 + starting * starting / (2 * Self.brake) + max(0, going - Self.brake))
        let seated = now - Self.running - Self.brake * 0.6
        let f = max(0, min(1, min(seated, Self.rest + Self.brake * 0.4 - seated) / 0.55))
        sit = f * f * (3 - 2 * f)
        isVisible = now > 0 && Self.start + distance < Self.end
    }

    func x(at distance: Double) -> Double {
        toLeft ? 1920 - (Self.start + distance) : Self.start + distance
    }

    /// Pfotenspuren: alle 30 Punkte ein Abdruck, der langsam verschneit.
    var prints: [(x: Double, side: Double, strength: Double)] {
        guard now > 0 else { return [] }
        return (0..<Int(max(0, distance - 24) / 30)).compactMap { i in
            let d = Double(i) * 30, pause = Self.start + d > Self.seat ? Self.rest + Self.brake : 0
            let age = now - d / Self.speed - pause
            return age < 9 ? (x(at: d), i.isMultiple(of: 2) ? 1 : -1, 1 - max(0, age) / 9) : nil
        }
    }
}

extension Characters {
    /// Kleine Katze, schaut nach rechts. `sit` 0…1: setzt sich und dreht den Kopf zum Zuschauer.
    static func cat(_ g: GraphicsContext, time t: Double, distance: Double, sit: Double, theme: Theme = .winter) {
        func p(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x, y: y) }
        func mix(_ a: Double, _ b: Double) -> Double { a + (b - a) * sit }
        let fur = Color(hex: 0x5D5678), dark = Color(hex: 0x453F5E), white = Color(hex: 0xFFF6EE), pink = Color(hex: 0xFF9DB5)
        // Die Beine hängen am zurückgelegten Weg, damit die Pfoten nicht rutschen.
        let step = distance / 58 * 2 * .pi, bob = abs(sin(step)) * 2.5 * (1 - sit)
        g.oval(mix(4, 2), 0, mix(62, 44), 8, .black.opacity(0.18))

        // Schwanz: beim Laufen hoch, im Sitzen um die Pfoten gelegt, die Spitze zuckt
        let flick = sin(t * 2.6) * 9 + max(0, sin(t * 1.1)) * sin(t * 9) * 4
        let root = p(mix(-38, -20), mix(-48, -14)), tip = p(mix(-62 + flick, -58), mix(-106, -26 + flick * 0.7))
        g.curve(root, p(mix(-74, -58), mix(-52, 2)), tip, fur, 13)
        g.oval(tip.x, tip.y, 8, 8, white)

        // Hintere Beinpaare dunkler, vordere hell
        func leg(_ x: Double, _ seatedX: Double, _ phase: Double, _ color: Color) {
            let swing = sin(step + phase) * 13 * (1 - sit), lift = max(0, cos(step + phase)) * 8 * (1 - sit)
            let foot = p(mix(x, seatedX) + swing, -6 - lift)
            g.line([p(mix(x, seatedX), mix(-36, -30)), foot], color, 13)
            g.oval(foot.x + 3, foot.y + 1, 9, 6.5, color == dark ? Color(hex: 0xD9CFDD) : white)
        }
        leg(-22, -8, .pi, dark)
        leg(34, 28, 0, dark)

        // Körper richtet sich beim Hinsetzen auf
        let body = g.turned(-60 * sit, around: 0, mix(-44, -40) - bob)
        body.oval(0, 0, mix(45, 40), mix(22, 27), fur)
        for x in [-22.0, -6, 10] { body.curve(p(x, mix(-21, -25)), p(x + 4, -13), p(x + 1, -5), dark, 5) }
        g.oval(mix(34, 20), mix(-42, -48) - bob, mix(12, 13), mix(15, 21), white)
        if sit > 0.05 { g.oval(-12, -17, 24 * sit, 17 * sit, fur) }
        leg(-32, -14, 0, fur)
        leg(26, 12, .pi, fur)

        // Kopf, schaut im Sitzen heraus und legt sich schief
        var h = g
        h.translateBy(x: mix(52, 20), y: mix(-72, -92) - bob)
        h.rotate(by: .degrees(sin(t * 1.5) * mix(2, 9)))
        let look = 7 * (1 - sit)
        for side in [-1.0, 1.0] {
            let twitch = side > 0 ? max(0, sin(t * 1.9) - 0.9) * 40 : 0
            h.shape([p(side * 24, -10), p(side * 23 + twitch, -37), p(side * 5, -23)], fur, round: 6)
            h.shape([p(side * 19, -17), p(side * 19 + twitch, -30), p(side * 11, -22)], pink, round: 3)
        }
        h.oval(0, 0, 30, 25, fur)
        for x in [-7.0, 0, 7] { h.line([p(x, -22), p(x * 0.8, -14)], dark, 3.5) }
        h.oval(look, 10, 15, 10, white)
        // Langsames Blinzeln heißt bei Katzen: Ich mag dich.
        let blink = t.truncatingRemainder(dividingBy: 2.9) < (sit > 0.5 ? 0.45 : 0.12)
        for side in [-1.0, 1.0] {
            let x = look + side * 12
            if blink {
                h.curve(p(x - 6, -2), p(x, 4), p(x + 6, -2), Color(hex: 0x221C33), 3)
            } else {
                h.oval(x, -2, 7.5, 8, Color(hex: 0xFFE27A))
                h.oval(x + look * 0.2, -2, mix(3, 5), 6.5, Color(hex: 0x221C33))
                h.oval(x + look * 0.2 + 1.8, -4.5, 1.8, 1.8, .white)
            }
            for i in 0..<2 {
                let y = 9 + Double(i) * 5
                h.line([p(look + side * 15, y), p(look + side * 33, y - 3 + Double(i) * 5)], .white.opacity(0.85), 1.6)
            }
        }
        h.shape([p(look - 3, 5), p(look + 3, 5), p(look, 8)], pink, round: 2.5)
        h.curve(p(look - 6, 11), p(look - 3, 15), p(look, 10), dark, 2.2)
        h.curve(p(look, 10), p(look + 3, 15), p(look + 6, 11), dark, 2.2)

        switch theme {
        case .christmas:   // Rentiergeweih
            for side in [-1.0, 1.0] {
                h.line([p(side * 9, -24), p(side * 15, -46), p(side * 25, -54)], Color(hex: 0x9A6236), 5)
                h.line([p(side * 14, -42), p(side * 7, -54)], Color(hex: 0x9A6236), 5)
            }
            h.curve(p(-22, -19), p(0, -29), p(22, -19), Color(hex: 0xD8344A), 5)
        case .newYear: h.placed(0, -21, scale: 0.42, turn: 8).partyHat(0xE8435A, 0xFFE27A, t)
        case .halloween:   // Hexenhütchen
            h.shape([p(-15, -23), p(15, -23), p(6, -54)], Color(hex: 0x5C3FA8), round: 4)
            h.oval(0, -22, 27, 5, Color(hex: 0x5C3FA8))
            h.line([p(-12, -28), p(12, -28)], Color(hex: 0xFF8A2A), 5)
        case .easter: h.placed(0, -20, scale: 0.55).bunnyEars(t, band: false); h.curve(p(-22, -17), p(0, -29), p(22, -17), Color(hex: 0xFF9FC4), 5)
        case .spring: h.flower(20, -24, 6, 0xFFFFFF, center: 0xFFC843)
        case .summer: h.placed(look, -1).sunglasses(12, 10, 0xFF6FA5)
        case .autumn: h.leaf(3, -30, 14, 0xD9532F, turn: 0.9)
        case .winter: break
        }

        // Halsband mit Glöckchen
        let neck = p(mix(42, 20), mix(-53, -69) - bob)
        g.curve(p(neck.x - 15, neck.y), p(neck.x, neck.y + 9), p(neck.x + 15, neck.y), Color(hex: Costume.of(theme).collar), 6)
        g.oval(neck.x, neck.y + 8 + sin(step * 2) * 1.5 * (1 - sit), 6, 6, Color(hex: 0xFFC843))
    }
}
