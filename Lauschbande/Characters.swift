import SwiftUI

/// Die Lauschbande: eigene Figuren, komplett im Code gezeichnet.
/// Nullpunkt ist jeweils die Standfläche in der Mitte, y zeigt nach unten, Höhe ca. 420 Punkte.
struct Pose {
    var bass = 0.0
    var mid = 0.0
    var treble = 0.0
    var time = 0.0
    var awake = true
    var theme = Theme.winter
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB, red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255,
                  blue: Double(hex & 255) / 255, opacity: opacity)
    }
}

extension GraphicsContext {
    func oval(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ color: Color) {
        fill(Path(ellipseIn: CGRect(x: x - rx, y: y - ry, width: rx * 2, height: ry * 2)), with: .color(color))
    }

    func line(_ points: [CGPoint], _ color: Color, _ width: Double) {
        var p = Path()
        p.addLines(points)
        stroke(p, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }

    func curve(_ a: CGPoint, _ control: CGPoint, _ b: CGPoint, _ color: Color, _ width: Double) {
        var p = Path()
        p.move(to: a)
        p.addQuadCurve(to: b, control: control)
        stroke(p, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round))
    }

    /// Kopie des Kontexts, um einen Punkt gedreht.
    func turned(_ degrees: Double, around x: Double, _ y: Double) -> GraphicsContext {
        var c = self
        c.translateBy(x: x, y: y)
        c.rotate(by: .degrees(degrees))
        return c
    }

    func eye(_ x: Double, _ y: Double, _ r: Double, _ pose: Pose, iris: Color) {
        let blink = pose.time.truncatingRemainder(dividingBy: 4.3) < 0.13
        guard pose.awake, !blink else {
            curve(CGPoint(x: x - r * 0.75, y: y), CGPoint(x: x, y: y + r * 0.8), CGPoint(x: x + r * 0.75, y: y),
                  Color(hex: 0x2B2140), 6)
            return
        }
        let look = sin(pose.time * 0.7) * r * 0.16
        oval(x, y, r, r, .white)
        oval(x + look, y, r * 0.68, r * 0.68, iris)
        oval(x + look, y, r * 0.42, r * 0.42, Color(hex: 0x1D1730))
        oval(x + look + r * 0.2, y - r * 0.24, r * 0.17, r * 0.17, .white)
    }

    func smile(_ x: Double, _ y: Double, _ w: Double, open: Double, _ color: Color) {
        var p = Path()
        p.move(to: CGPoint(x: x - w, y: y))
        p.addQuadCurve(to: CGPoint(x: x + w, y: y), control: CGPoint(x: x, y: y + w * 0.9 + open * 40))
        if open > 0.12 {
            p.addQuadCurve(to: CGPoint(x: x - w, y: y), control: CGPoint(x: x, y: y + w * 0.35))
            fill(p, with: .color(Color(hex: 0x7A2540)))
        }
        stroke(p, with: .color(color), style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
    }
}

extension GraphicsContext {
    func shape(_ points: [CGPoint], _ color: Color, round: Double = 8) {
        var p = Path()
        p.addLines(points)
        p.closeSubpath()
        fill(p, with: .color(color))
        stroke(p, with: .color(color), style: StrokeStyle(lineWidth: round, lineJoin: .round))
    }

    func star(_ x: Double, _ y: Double, _ r: Double, _ color: Color, turn: Double = 0) {
        shape((0..<10).map { i in
            let a = Double(i) * .pi / 5 - .pi / 2 + turn, d = i.isMultiple(of: 2) ? r : r * 0.48
            return CGPoint(x: x + cos(a) * d, y: y + sin(a) * d)
        }, color, round: r * 0.2)
    }

    func cheeks(_ dx: Double, _ y: Double) {
        for side in [-1.0, 1.0] { oval(side * dx, y, 19, 12, Color(hex: 0xFF7F9F, opacity: 0.55)) }
    }
}

enum Characters {
    private static func p(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x, y: y) }

    // MARK: Tamba, das Einhorn (tanzt zu den Bässen)
    static func tamba(_ base: GraphicsContext, _ pose: Pose) {
        var g = base
        let hop = pose.bass * 24
        g.oval(0, 0, 118 - hop, 14, .black.opacity(0.22))
        g.translateBy(x: 0, y: -hop)
        let theme = pose.theme
        let coat = Color(hex: 0xFFF4EC), shade = Color(hex: 0xF3D9E4), gold = Color(hex: 0xFFC843)
        let mane = [0xFF7DA8, 0xFFB65C, 0x6FD6C2, 0x7FA8FF, 0xB48CFF].map { Color(hex: UInt32($0)) }
        let sway = sin(pose.time * 2.4) * (pose.awake ? 5 + pose.mid * 14 : 3)

        // Schweif
        for (i, color) in mane.enumerated() {
            let o = Double(i) * 13
            g.curve(p(66, -58 - o * 0.4), p(158 + sway, -150 + o), p(152 + sway * 1.6 - o * 0.4, -18 - o * 0.7), color, 17)
        }
        // Mähne hinter dem Kopf
        for side in [-1.0, 1.0] {
            for i in 0..<5 {
                let f = Double(i)
                g.oval(side * (76 + 14 * sin(f * 0.9)) + sway * f * 0.35, -336 + f * 39, 38 - f * 2, 34, mane[(i + (side > 0 ? 2 : 0)) % 5])
            }
        }
        if theme == .halloween {   // Umhang
            g.shape([p(-56, -196), p(56, -196), p(124 + sway, -34), p(-124 + sway, -34)], Color(hex: 0x5C3FA8), round: 22)
            g.shape([p(-46, -190), p(46, -190), p(104 + sway, -40), p(-104 + sway, -40)], Color(hex: 0xF08426), round: 14)
        }
        // Körper und Hufe
        g.oval(0, -100, 82, 94, coat)
        g.oval(0, -84, 50, 62, shade.opacity(0.55))
        if theme == .summer {   // Schwimmreifen
            var ring = Path()
            ring.move(to: p(-96, -112))
            ring.addCurve(to: p(96, -112), control1: p(-100, -50), control2: p(100, -50))
            g.stroke(ring, with: .color(.white), style: StrokeStyle(lineWidth: 40, lineCap: .round))
            g.stroke(ring, with: .color(Color(hex: 0xFF6F61)), style: StrokeStyle(lineWidth: 40, dash: [30, 30], dashPhase: 15))
            g.curve(p(-92, -120), p(0, -62), p(92, -120), .white.opacity(0.45), 6)
        }
        for side in [-1.0, 1.0] {
            g.oval(side * 46, -30, 36, 30, coat)
            g.oval(side * 48, -11, 34, 15, gold)
            let lift = pose.awake ? max(0, sin(pose.time * 8) * side) * (14 + pose.bass * 52) : 0
            let hoof = p(side * 104, -130 - lift)
            g.line([p(side * 58, -146), hoof], coat, 36)
            g.oval(hoof.x + side * 6, hoof.y, 21, 22, gold)
            guard side < 0 else { continue }
            let swing = g.placed(hoof.x - 8, hoof.y + 16, turn: -sway * 0.8)
            if theme == .easter { swing.placed(0, 66).basket(30) }
            if theme == .halloween {   // Eimerchen für Süßes
                swing.curve(p(-22, 24), p(0, -20), p(22, 24), Color(hex: 0x3A2466), 5)
                swing.placed(0, 66).pumpkin(30, pose.time)
            }
        }
        switch theme {
        case .christmas: g.placed(0, -186).scarf(62, 0xD8344A, 0xFFFFFF, sway * 0.6)
        case .autumn: g.placed(0, -186).scarf(62, 0xF2B23C, 0xB5482F, sway * 0.6)
        case .spring: g.placed(0, -186).garland(70, 42, [0xFFB3D1, 0xFFFFFF, 0xFFE27A])
        default: break
        }
        // Ohren, Kopf, Horn
        for side in [-1.0, 1.0] {
            g.shape([p(side * 46, -338), p(side * 86, -392), p(side * 88, -318)], coat, round: 14)
            g.shape([p(side * 62, -340), p(side * 80, -370), p(side * 80, -330)], Color(hex: 0xFFB3C8), round: 6)
        }
        g.oval(0, -278, 98, 84, coat)
        g.shape([p(-19, -346), p(19, -346), p(0, -428)], gold, round: 8)
        for i in 0..<3 {
            let f = Double(i), w = 17 - f * 5
            g.line([p(-w, -354 - f * 22), p(w, -364 - f * 22)], Color(hex: theme == .christmas ? 0xD8344A : 0xFFF0B8), 5)
        }
        if pose.awake {
            g.oval(0, -400, 30 + pose.bass * 26, 40 + pose.bass * 26, gold.opacity(0.12 + pose.bass * 0.2))
        }
        for i in 0..<4 {
            g.oval(-39 + Double(i) * 26 + sway * 0.3, -346 + abs(Double(i) - 1.5) * 6, 21, 22, mane[(i + 1) % 5])
        }
        g.oval(0, -226, 54, 47, Color(hex: 0xF6E4EE))
        for side in [-1.0, 1.0] { g.turned(side * 28, around: side * 27, -226).oval(0, 0, 4, 6, Color(hex: 0xB98AA6)) }
        g.eye(-46, -286, 25, pose, iris: Color(hex: 0x7B5BD6))
        g.eye(46, -286, 25, pose, iris: Color(hex: 0x7B5BD6))
        g.cheeks(80, -252)
        g.smile(0, -210, 18, open: pose.awake ? pose.bass * 0.8 : 0, Color(hex: 0x8C3F66))
        switch theme {
        case .christmas: g.placed(66, -350, scale: 0.78, turn: 24).santaHat(sway * 0.8)
        case .newYear:
            g.placed(0, -178).bow(34, 0x8B4FD0)
            g.placed(62, -352, scale: 0.85, turn: 22).partyHat(0x2FA3C7, 0xFFE27A, pose.time)
        case .halloween: g.placed(0, -178).bow(30, 0x5C3FA8)
        case .easter: g.placed(0, -176).bow(32, 0xFF8FB8)
        case .spring: g.flower(-66, -344, 13, 0xFFFFFF, center: 0xFFC843)
        case .summer: g.placed(0, -284).sunglasses(46, 34, 0xFF6F61)
        case .autumn:
            g.leaf(-62, -352, 26, 0xD9532F, turn: -0.7)
            g.leaf(-36, -364, 21, 0xF2B23C, turn: 0.4)
        case .winter: break
        }
    }

    // MARK: Lumi, die Fee (flattert und zaubert zu den hohen Tönen)
    static func lumi(_ base: GraphicsContext, _ pose: Pose, shadow: Bool = true) {
        var g = base
        let float = pose.awake ? 34 + sin(pose.time * 2.1) * 12 + pose.treble * 22 : 6
        if shadow { g.oval(0, 0, 84 - float * 0.4, 11, .black.opacity(0.2)) }
        g.translateBy(x: 0, y: -float)
        let skin = Color(hex: 0xF6C9A4), hair = Color(hex: 0x2F9E9A)
        let theme = pose.theme, look = Costume.of(theme), dress = Color(hex: look.dress)

        // Flügel
        let flap = pose.awake ? sin(pose.time * 13) * (6 + pose.treble * 16) : -14
        for side in [-1.0, 1.0] {
            let up = g.turned(side * (52 + flap), around: side * 18, -190)
            up.oval(0, -84, 46, 88, Color(hex: look.wing, opacity: 0.8))
            up.oval(0, -94, 25, 58, Color(hex: look.wingInner, opacity: 0.9))
            let low = g.turned(side * (118 + flap * 0.6), around: side * 16, -160)
            low.oval(0, -56, 32, 60, Color(hex: look.wingLow, opacity: 0.85))
        }
        // Beine und Schuhe
        for side in [-1.0, 1.0] {
            let kick = pose.awake ? sin(pose.time * 3 + side) * 5 : 0
            g.line([p(side * 20, -76), p(side * 22 + kick, -20)], skin, 18)
            g.oval(side * 25 + kick, -12, 20, 12, Color(hex: 0x7A4BB5))
        }
        // Blütenkleid
        for i in 0..<5 {
            g.turned(Double(i - 2) * 21, around: 0, -186).oval(0, 78, 25, 50, i.isMultiple(of: 2) ? dress : Color(hex: look.petal))
        }
        g.oval(0, -168, 44, 46, dress)
        // Linker Arm winkt, rechter hält den Zauberstab
        let wave = pose.awake ? pose.mid * 40 : 0
        g.line([p(-34, -188), p(-86, -166 - wave)], skin, 20)
        let lift = pose.awake ? 26 + pose.treble * 40 : -34
        let hand = p(116, -176 - lift * 0.7)
        g.line([p(34, -188), hand], skin, 20)
        let tip = p(hand.x + 38, hand.y - 58)
        g.line([hand, tip], Color(hex: 0x7A4BB5), 8)
        let glow = pose.awake ? pose.treble : 0
        g.oval(tip.x, tip.y, 30 + glow * 34, 30 + glow * 34, Color(hex: 0xFFE27A, opacity: 0.18 + glow * 0.25))
        g.star(tip.x, tip.y, 25 + glow * 9, Color(hex: 0xFFE27A), turn: sin(pose.time * 2) * 0.3)
        if pose.awake {
            for i in 0..<6 {
                let f = (pose.time * 0.6 + Double(i) / 6).truncatingRemainder(dividingBy: 1)
                let a = Double(i) * 1.05 + pose.time * 0.4
                g.star(tip.x + cos(a) * (34 + f * 62), tip.y + sin(a) * (34 + f * 62), 9 * (1 - f) + 2,
                       .white.opacity((1 - f) * (0.3 + glow * 0.7)))
            }
        }
        if theme == .easter { g.placed(0, -362).bunnyEars(pose.time, band: false) }
        // Haare, Kopf, Blütenkranz
        for side in [-1.0, 1.0] {
            g.oval(side * 74, -262, 34, 46, hair)
            g.oval(side * 86, -222, 24, 26, hair)
        }
        g.oval(0, -296, 98, 88, hair)
        for side in [-1.0, 1.0] { g.shape([p(side * 74, -272), p(side * 116, -298), p(side * 78, -248)], skin, round: 10) }
        g.oval(0, -274, 82, 76, skin)
        g.oval(-36, -336, 50, 27, hair)
        g.oval(38, -338, 48, 25, hair)
        for i in 0..<5 {
            let x = -72 + Double(i) * 36, y = -346 - (1 - pow((Double(i) - 2) / 2, 2)) * 24
            switch theme {
            case .christmas:   // Stechpalme
                g.leaf(x - 9, y, 17, 0x2C7D59, turn: -1.2)
                g.leaf(x + 9, y, 17, 0x3E9B6B, turn: 1.2)
                for (dx, dy) in [(-5.0, 2.0), (5, 2), (0, -6)] { g.oval(x + dx, y + dy, 5.5, 5.5, Color(hex: 0xE8435A)) }
            case .autumn:
                g.leaf(x - 8, y, 18, look.wreath[i], turn: -0.8)
                g.leaf(x + 8, y - 2, 18, look.wreath[(i + 1) % 5], turn: 0.7)
            case .halloween where i.isMultiple(of: 2): g.placed(x, y + 16).pumpkin(18, pose.time, face: false)
            default: g.flower(x, y, theme == .summer ? 12 : 9, look.wreath[i], center: theme == .summer ? 0xFFC843 : 0xE8783C)
            }
        }
        if theme == .newYear { g.placed(0, -368, scale: 0.95, turn: sin(pose.time * 2) * 4).partyHat(0xE8435A, 0xFFE27A, pose.time) }
        g.eye(-34, -278, 23, pose, iris: Color(hex: 0x3C8D5E))
        g.eye(34, -278, 23, pose, iris: Color(hex: 0x3C8D5E))
        g.oval(0, -256, 7, 5, Color(hex: 0xE39F7C))
        g.cheeks(58, -248)
        g.smile(0, -238, 20, open: pose.awake ? pose.treble * 0.8 : 0, Color(hex: 0x8C3F4F))
    }

    // MARK: Krimela, die nette Hexe (singt, und ihr Kessel blubbert zu den Stimmen)
    static func krimela(_ base: GraphicsContext, _ pose: Pose) {
        let g = base
        let skin = Color(hex: 0xA8694A), hair = Color(hex: 0x3A2030), sun = Color(hex: 0xFFC843)
        let theme = pose.theme, look = Costume.of(theme), robe = Color(hex: look.robe), felt = Color(hex: look.hat)
        g.oval(0, 0, 132, 14, .black.opacity(0.22))
        let sway = pose.awake ? sin(pose.time * 2.2 + 1) * (2 + pose.mid * 5) : 0
        var b = g
        b.rotate(by: .degrees(sway))

        // Umhang
        b.shape([p(-42, -206), p(42, -206), p(104, -18), p(-104, -18)], robe, round: 26)
        for (x, y) in [(-78.0, -44.0), (80, -60), (-56, -118), (58, -128)] { b.star(x, y, 10, Color(hex: look.robeStar)) }
        // Locken
        for side in [-1.0, 1.0] {
            for i in 0..<4 {
                let f = Double(i)
                b.oval(side * (74 + 10 * sin(f * 1.4)), -308 + f * 34, 33, 30, hair)
            }
        }
        b.oval(0, -266, 84, 78, skin)
        for x in [-46.0, -16, 16, 46] { b.oval(x, -324, 25, 22, hair) }
        if theme == .christmas || theme == .autumn {
            b.placed(0, -192).scarf(56, theme == .christmas ? 0xFFF3DC : 0xF2B23C, theme == .christmas ? 0xD8344A : 0x4F8A57, sway)
        }
        // Hut mit Knick, die Spitze wippt
        let nod = sin(pose.time * 3) * (3 + pose.mid * 12)
        if theme == .easter { b.placed(-8, -372, scale: 1.05).bunnyEars(pose.time, band: false) }
        b.shape([p(-66, -342), p(66, -342), p(36, -396), p(58 + nod, -428), p(4, -424)], felt, round: 14)
        switch theme {
        case .christmas: b.oval(64 + nod, -424, 17, 17, .white)
        case .autumn: b.leaf(64 + nod, -426, 20, 0xF2B23C, turn: 0.6)
        case .spring: b.flower(64 + nod, -424, 10, 0xFFB3D1)
        default: b.star(64 + nod, -424, 15, sun, turn: nod * 0.03)
        }
        b.shape([p(-66, -340), p(66, -340), p(58, -358), p(-56, -358)], Color(hex: look.band), round: 6)
        b.oval(0, -334, 118, 19, felt)
        switch theme {
        case .christmas: b.fur(p(-92, -338), p(92, -338), 28)
        case .halloween: b.placed(-34, -340).pumpkin(20, pose.time, face: false)
        case .easter: for (i, x) in [-34.0, 0, 34].enumerated() { b.egg(x, -354, 12, i, turn: x * 0.4) }
        case .spring: for (i, x) in [-50.0, -25, 0, 25, 50].enumerated() { b.flower(x, -350, 7.5, [0xFFFFFF, 0xFFB3D1][i % 2], center: 0xFFC843) }
        case .summer: b.flower(-40, -352, 11, 0xFF6FA5, center: 0xFFC843)
        case .autumn: b.leaf(-44, -354, 20, 0xD9532F, turn: -0.9); b.leaf(-24, -356, 17, 0xF2B23C, turn: 0.5)
        case .newYear: for x in [-40.0, 0, 40] { b.star(x, -349, 8, .white) }
        case .winter: break
        }
        // Gesicht mit runder Brille
        b.eye(-36, -272, 23, pose, iris: Color(hex: 0xC9822B))
        b.eye(36, -272, 23, pose, iris: Color(hex: 0xC9822B))
        for x in [-36.0, 36] {
            b.stroke(Path(ellipseIn: CGRect(x: x - 31, y: -303, width: 62, height: 62)), with: .color(sun), lineWidth: 6)
        }
        b.curve(p(-6, -274), p(0, -280), p(6, -274), sun, 6)
        b.oval(0, -244, 11, 9, Color(hex: 0x8D5238))
        b.cheeks(62, -238)
        b.smile(0, -226, 23, open: pose.awake ? pose.mid : 0, Color(hex: 0x5A2030))

        // Zauberkessel mit bunten Blasen
        let iron = Color(hex: look.iron)
        if pose.awake {
            for i in 0..<8 {
                let f = (pose.time * (0.35 + Double(i % 3) * 0.08) + Double(i) / 8).truncatingRemainder(dividingBy: 1)
                let r = (7 + Double(i % 3) * 4) * (0.6 + pose.mid * 0.9)
                let side = i.isMultiple(of: 2) ? -1.0 : 1.0
                g.bubble(theme, i, side * (52 + f * 46) + sin(pose.time * 2 + Double(i)) * 8, -112 - f * 120, r,
                         (1 - f) * 0.9, turn: sin(pose.time + Double(i)))
            }
        }
        for side in [-1.0, 1.0] { g.oval(side * 48, -8, 13, 11, iron) }
        g.oval(0, -58, 88, 54, iron)
        decorateKettle(g, theme, pose)
        g.oval(-44, -62, 12, 24, .white.opacity(0.13))
        g.oval(0, -100, 92, 21, Color(hex: look.rim))
        g.oval(0, -102, 78, 14, Color(hex: look.brew))
        // Rühren mit beiden Händen
        let stir = pose.awake ? sin(pose.time * 3.2) * (12 + pose.mid * 26) : 0
        g.line([p(stir * 0.4, -170), p(stir, -104)], Color(hex: 0xD9A05B), 11)
        for side in [-1.0, 1.0] {
            g.line([p(side * 62, -184), p(side * 48 + stir * 0.3, -148), p(stir * 0.5 + side * 9, -160)], robe, 26)
            g.oval(stir * 0.5 + side * 8, -160, 14, 14, skin)
        }
    }

    private static func decorateKettle(_ g: GraphicsContext, _ theme: Theme, _ pose: Pose) {
        switch theme {
        case .christmas:
            for (x, y) in [(-52.0, -44.0), (0, -34), (52, -44), (-26, -68), (28, -68)] { g.star(x, y, 10, Color(hex: 0xFFE27A)) }
        case .halloween:   // der Kessel ist ein lachender Kürbis
            for side in [-1.0, 1.0] {
                g.curve(p(side * 34, -100), p(side * 62, -58), p(side * 34, -10), Color(hex: 0xC9611A), 5)
                g.shape([p(side * 30 - 12, -56), p(side * 30 + 12, -56), p(side * 30, -74)], Color(hex: 0xFFE27A), round: 5)
            }
            g.path(Color(hex: 0xFFE27A)) {
                $0.move(to: p(-40, -42))
                $0.addQuadCurve(to: p(40, -42), control: p(0, -30))
                $0.addQuadCurve(to: p(-40, -42), control: p(0, 0))
            }
            g.shape([p(-7, -35), p(7, -35), p(6, -27), p(-6, -27)], Color(hex: 0xF08426), round: 2)
        case .easter:
            g.line((0..<11).map { p(-75 + Double($0) * 15, $0.isMultiple(of: 2) ? -48 : -64) }, Color(hex: 0xFFE27A), 8)
            for x in [-45.0, -15, 15, 45] { g.oval(x, -32, 6, 6, .white) }
        case .spring:
            for (i, x) in [-46.0, 0, 46].enumerated() { g.flower(x, -46, 9, [0xFFE27A, 0xFFFFFF, 0xFFE27A][i]) }
        case .newYear:
            for (x, y) in [(-50.0, -52.0), (-18, -36), (16, -62), (48, -44)] { g.star(x, y, 9, Color(hex: 0xFFE27A), turn: pose.time * 0.4 + x) }
        case .winter, .summer, .autumn: break
        }
    }

    // MARK: Das Kind mit den braunen Zöpfen (tanzt nur in der Tanzszene mit)
    static func child(_ base: GraphicsContext, _ pose: Pose) {
        var g = base
        let t = pose.time, beat = sin(t * 5.2)
        let hop = max(0, beat) * 8 + pose.bass * 34
        g.oval(0, 0, 96 - hop * 0.6, 13, .black.opacity(0.22))
        g.translateBy(x: 0, y: -hop)
        g.rotate(by: .degrees(sin(t * 2.6) * (3 + pose.mid * 4)))
        let skin = Color(hex: 0xF5CDA6), hair = Color(hex: 0x5A3522), shine = Color(hex: 0x7A4B30)
        let theme = pose.theme, look = Costume.of(theme)
        let dress = Color(hex: look.kid), cream = Color(hex: 0xFFF3DC), sun = Color(hex: 0xFFC843)

        // Beine tippen im Wechsel auf
        for side in [-1.0, 1.0] {
            let step = max(0, beat * side) * (14 + pose.bass * 18)
            let foot = p(side * (28 + step * 0.9), -22 - step)
            g.line([p(side * 22, -92), foot], cream, 24)
            g.line([p(foot.x - side * 4, foot.y + 2), p(foot.x + side * 12, foot.y + 8)], Color(hex: look.kidShoe), 27)
        }
        // Kleid, der Rock schwingt mit
        let swing = sin(t * 2.6 - 0.6) * (7 + pose.mid * 12)
        g.shape([p(-30, -196), p(30, -196), p(82 + swing, -84), p(-82 + swing, -84)], dress, round: 24)
        g.curve(p(-84 + swing, -88), p(swing, -70), p(84 + swing, -88), Color(hex: look.kidTrim), 10)
        switch theme {
        case .halloween:   // Kürbiskleid
            for side in [-1.0, 1.0] { g.oval(side * 17 + swing * 0.4, -144, 6.5, 8, Color(hex: 0x4A2413)) }
            g.path(Color(hex: 0x4A2413)) {
                $0.move(to: p(-26 + swing * 0.5, -124))
                $0.addQuadCurve(to: p(26 + swing * 0.5, -124), control: p(swing * 0.5, -116))
                $0.addQuadCurve(to: p(-26 + swing * 0.5, -124), control: p(swing * 0.5, -90))
            }
        case .easter: g.egg(swing * 0.3, -140, 18, 0)
        case .spring: for (i, x) in [-44.0, -16, 14, 42].enumerated() { g.flower(x + swing * 0.7, i.isMultiple(of: 2) ? -112 : -138, 7, 0xFFFFFF, center: 0xFFC843) }
        case .summer: for y in [-160.0, -134, -108] { g.curve(p(-(34 - y * 0.02 + (y + 196) * 0.42) + swing * (y + 196) / 112, y), p(swing * 0.6, y + 14), p(34 + (y + 196) * 0.42 + swing * (y + 196) / 112, y), .white, 7) }
        case .autumn: for y in [-166.0, -142, -118] { g.oval(swing * 0.3, y, 5, 5, Color(hex: 0x2F7FB8)) }
        default: g.star(swing * 0.3, -142, 17, sun)
        }

        // Haare hinter dem Kopf, dann die Zöpfe: sie schwingen der Bewegung hinterher
        g.oval(0, -292, 97, 90, hair)
        for side in [-1.0, 1.0] {
            let lag = sin(t * 2.6 - 1.1) * (10 + pose.mid * 14) + side * (6 + pose.bass * 26)
            for i in 0..<5 {
                let f = Double(i) / 4
                let x = side * (92 + 16 * sin(f * 2.2)) + lag * f, y = -250 + f * 104 - pose.bass * f * 26
                g.oval(x, y, 23 - f * 6, 20 - f * 3, hair)
                g.curve(p(x - 11, y - 5), p(x, y + 7), p(x + 11, y - 5), shine, 4)
                if i == 4 {
                    g.oval(x, y + 19, 9, 8, dress)
                    g.shape([p(x - 5, y + 28), p(x + 5, y + 28), p(x + 11, y + 48), p(x - 11, y + 48)], hair, round: 8)
                }
            }
        }
        // Arme: mal hoch, mal zur Seite
        for side in [-1.0, 1.0] {
            let up = 0.5 + 0.5 * sin(t * 2.6 + side * 0.9)
            let hand = p(side * (142 - up * 8), -168 - up * 78 - pose.treble * 30)
            g.line([p(side * 32, -182), p(side * 88, -166 - up * 14), hand], dress, 24)
            g.oval(hand.x, hand.y, 16, 16, skin)
        }
        // Kopf mit Pony
        for side in [-1.0, 1.0] { g.oval(side * 82, -262, 14, 17, skin) }
        g.oval(0, -270, 83, 76, skin)
        var fringe = Path()
        fringe.move(to: p(-86, -282))
        fringe.addCurve(to: p(86, -282), control1: p(-82, -392), control2: p(82, -392))
        fringe.addQuadCurve(to: p(28, -318), control: p(62, -312))
        fringe.addQuadCurve(to: p(-28, -318), control: p(0, -306))
        fringe.addQuadCurve(to: p(-86, -282), control: p(-62, -312))
        g.fill(fringe, with: .color(hair))
        g.curve(p(-46, -344), p(0, -372), p(46, -344), shine, 7)
        for side in [-1.0, 1.0] {   // Schleifen über den Zöpfen
            let x = side * 90
            g.shape([p(x, -290), p(x - 20, -304), p(x - 20, -276)], dress, round: 8)
            g.shape([p(x, -290), p(x + 20, -304), p(x + 20, -276)], dress, round: 8)
            g.oval(x, -290, 8, 8, sun)
        }
        for side in [-1.0, 1.0] {
            g.eye(side * 33, -270, 21, pose, iris: Color(hex: 0x5B3420))
            g.curve(p(side * 20, -301), p(side * 34, -308), p(side * 48, -300), hair, 5)
        }
        g.oval(0, -250, 7, 5, Color(hex: 0xE3A47E))
        g.cheeks(56, -242)
        g.smile(0, -234, 21, open: 0.35 + pose.mid * 0.5, Color(hex: 0x8C3F4F))
        switch theme {
        case .christmas: g.placed(0, -330, scale: 1.45, turn: -4).santaHat(swing)
        case .newYear: g.placed(4, -350, scale: 1.05, turn: 6).partyHat(0x2FA3C7, 0xFFE27A, t)
        case .halloween:   // Kürbisstiel mit Blättern
            g.curve(p(0, -350), p(2, -374), p(16, -382), Color(hex: 0x4F8A3F), 13)
            g.leaf(-22, -356, 22, 0x4F9A4A, turn: -1.3)
            g.leaf(24, -354, 22, 0x6DBB5C, turn: 1.3)
        case .easter: g.placed(0, -346, scale: 1.05).bunnyEars(t)
        case .spring: for i in 0..<5 { let f = Double(i) - 2; g.flower(f * 30, -350 + f * f * 6, 8.5, [0xFFFFFF, 0xFFB3D1][i % 2], center: 0xFFC843) }
        case .summer: g.placed(0, -332, scale: 1.2, turn: -3).strawHat(0xFF6F61)
        case .autumn: g.placed(0, -318, scale: 1.18).beanie(0xD9532F, 0xFFE9A8)
        case .winter: break
        }
    }

    /// Was vorn am Besen der kleinen Hexe baumelt.
    private static func cargo(_ g: GraphicsContext, _ theme: Theme, _ t: Double) {
        guard theme != .winter else { return }
        if theme == .newYear {   // Luftballons ziehen nach oben
            for (x, y, color) in [(-16.0, -62.0, 0xE8435A), (18, -70, 0xFFC843)] {
                g.curve(.zero, p(x * 0.2, -30), p(x, y + 20), .white.opacity(0.8), 2)
                g.oval(x, y, 17, 21, Color(hex: UInt32(color)))
                g.oval(x - 6, y - 8, 4, 6, .white.opacity(0.5))
            }
            return
        }
        g.line([.zero, p(0, 18)], Color(hex: 0xFFF3DC), 3)
        switch theme {
        case .christmas: g.placed(0, 56).gift(40, 32, 0x3E9B6B, 0xFFE27A)
        case .halloween:
            g.oval(0, 38, 34, 32, Color(hex: 0xFFE27A, opacity: 0.25))
            g.placed(0, 56).pumpkin(24, t)
        case .easter: g.placed(0, 62).basket(22)
        case .spring:   // Blumenstrauß
            g.shape([p(-5, 46), p(5, 46), p(10, 24), p(-10, 24)], Color(hex: 0x6DBB5C), round: 4)
            for (i, x) in [-13.0, 0, 13].enumerated() { g.flower(x, i == 1 ? 14 : 20, 6, [0xFFE27A, 0xFFFFFF, 0xFFB3D1][i]) }
        case .summer:   // Sandeimer
            g.curve(p(-15, 24), p(0, 8), p(15, 24), .white, 3)
            g.shape([p(-15, 24), p(15, 24), p(11, 50), p(-11, 50)], Color(hex: 0x21A5C4), round: 6)
            g.star(0, 37, 7, Color(hex: 0xFFE27A))
        case .autumn:   // Laterne
            g.oval(0, 38, 36, 34, Color(hex: 0xFFE27A, opacity: 0.22))
            g.star(0, 38, 24, Color(hex: 0xF2B23C))
            g.star(0, 38, 13, Color(hex: 0xFFF3B0))
        case .winter, .newYear: break
        }
    }

    // MARK: Fliegende Hexe, klein am Himmel
    /// `wave` 0…1: dreht sich zum Zuschauer und winkt. `joy` 0…1: jubelt, zum Beispiel im Looping.
    static func flyer(_ g: GraphicsContext, _ pose: Pose, wave: Double = 0, joy: Double = 0, winks: Bool = false) {
        let t = pose.time
        let theme = pose.theme, wears = Costume.of(theme)
        let coat = Color(hex: wears.coat), dark = Color(hex: wears.coatDark), cape = Color(hex: wears.cape), sun = Color(hex: 0xFFC843)
        let skin = Color(hex: 0xF6C9A4), hair = Color(hex: 0xF08A3C), cream = Color(hex: 0xFFF3DC), boot = Color(hex: 0x3B2C5E)
        let wood = Color(hex: 0x8A5230), straw = Color(hex: 0xE3B062)
        func flutter(_ delay: Double, _ size: Double) -> Double { sin(t * 7 - delay) * size + sin(t * 3.1 - delay) * size * 0.5 }

        // Umhang weht nach hinten
        var cloth = Path()
        cloth.move(to: p(8, -48))
        cloth.addCurve(to: p(-104, -34 + flutter(2, 9)), control1: p(-30, -62 + flutter(0.6, 4)), control2: p(-66, -26 + flutter(1.3, 8)))
        cloth.addQuadCurve(to: p(-92, 6 + flutter(2.2, 9)), control: p(-92, -14 + flutter(2, 7)))
        cloth.addCurve(to: p(-14, 8), control1: p(-66, 16 + flutter(1.4, 7)), control2: p(-38, -4 + flutter(0.7, 4)))
        cloth.closeSubpath()
        g.fill(cloth, with: .color(cape))
        g.curve(p(-14, -34), p(-52, -26 + flutter(1.1, 7)), p(-88, -18 + flutter(2, 8)), Color(hex: wears.capeLine), 4)

        // Beine mit Ringelstrümpfen, das hintere zuerst
        let kick = sin(t * 2.6) * 4 + joy * 10
        for (hip, knee, foot) in [(p(12, 10), p(44, 20), p(48 + kick, 50)), (p(0, 12), p(28, 26), p(24 - kick, 57))] {
            var leg = Path()
            leg.addLines([hip, knee, foot])
            g.stroke(leg, with: .color(cream), style: StrokeStyle(lineWidth: 12, lineCap: .round, lineJoin: .round))
            g.stroke(leg, with: .color(coat), style: StrokeStyle(lineWidth: 12, lineJoin: .round, dash: [6, 7]))
            g.line([p(foot.x - 2, foot.y + 2), p(foot.x + 11, foot.y + 5)], boot, 14)
            g.curve(p(foot.x + 10, foot.y + 5), p(foot.x + 22, foot.y + 6), p(foot.x + 20, foot.y - 5), boot, 6)
        }

        // Besen: Reisig, Bindung, Stiel
        var brush = Path()
        brush.move(to: p(-62, 14))
        brush.addQuadCurve(to: p(-142, -6 + flutter(1.5, 3)), control: p(-96, -8))
        for i in 0..<5 {
            let y = -6 + Double(i) * 12
            brush.addLine(to: p(-128, y + 5))
            brush.addLine(to: p(-144 + abs(Double(i) - 1.5) * 4, y + 12 + flutter(1.5 + Double(i) * 0.4, 3)))
        }
        brush.addQuadCurve(to: p(-62, 32), control: p(-92, 52))
        brush.closeSubpath()
        g.fill(brush, with: .color(straw))
        for i in 0..<4 {
            let y = Double(i) * 11
            g.curve(p(-70, 18 + y * 0.3), p(-96, 8 + y * 0.9), p(-124, 2 + y * 1.1), Color(hex: 0xB98238), 3)
        }
        g.curve(p(-64, 23), p(20, 30), p(104, 8), wood, 10)
        g.curve(p(-58, 20), p(20, 27), p(98, 7), Color(hex: 0xB97A4C), 3)
        for x in [-66.0, -76] { g.line([p(x, 13), p(x, 33)], dark, 5) }

        cargo(g.placed(92, 14, turn: sin(t * 2.3) * 10 + joy * 12), theme, t)
        // Zopf weht hinterher
        for i in 0..<5 {
            let f = Double(i)
            g.oval(-20 - f * 15, -66 + f * 5 + flutter(f * 0.6, 1 + f * 2), 13 - f * 1.3, 11 - f, hair)
        }
        let end = p(-92, -44 + flutter(3, 10))
        g.oval(end.x, end.y, 6, 6, sun)
        g.shape([end, p(end.x - 16, end.y - 7), p(end.x - 16, end.y + 9)], hair, round: 5)

        // Kleid, hinterer Arm hält den Stiel
        g.line([p(20, -34), p(40, -12), p(66, 14)], dark, 13)
        g.oval(68, 15, 8, 8, skin)
        g.shape([p(-8, -44), p(20, -44), p(34, 14), p(-36, 14)], coat, round: 14)
        g.curve(p(-40, 17), p(-2, 25), p(38, 17), cream, 5)
        for y in [-26.0, -10] { g.oval(10, y, 3.5, 3.5, sun) }
        g.line([p(-8, -47), p(20, -47)], cape, 9)
        g.star(8, -46, 7, sun)

        // Kopf: schaut nach vorn, beim Winken zum Zuschauer
        var h = g
        h.translateBy(x: 8, y: -52)
        h.rotate(by: .degrees(sin(t * 2.1) * 2 - wave * 7 - joy * 6))
        h.translateBy(x: -8, y: 52)
        let look = 10 * (1 - wave)
        h.oval(6, -80, 38, 35, hair)
        h.oval(10, -78, 34, 31, skin)
        for (x, y) in [(-19.0, -92.0), (-2, -101), (16, -103), (32, -97)] { h.oval(x, y, 12, 10, hair) }
        let blink = t.truncatingRemainder(dividingBy: 3.7) < 0.13
        for side in [-1.0, 1.0] {
            let x = 8 + look + side * 14 - (side > 0 ? look * 0.25 : 0), y = -78.0
            if blink || joy > 0.6 || (side > 0 && winks) {
                h.curve(p(x - 7, y + 1), p(x, y - 8), p(x + 7, y + 1), Color(hex: 0x2B2140), 3.5)
            } else {
                h.oval(x, y, 9, 10, .white)
                h.oval(x + look * 0.2, y + 0.5, 6.4, 7.4, Color(hex: 0x3C8D5E))
                h.oval(x + look * 0.2, y + 0.5, 4, 4.8, Color(hex: 0x1D1730))
                h.oval(x + look * 0.2 + 2, y - 2, 1.9, 1.9, .white)
            }
            h.oval(8 + look * 0.8 + side * 22, -66, 6.5, 4.5, Color(hex: 0xFF7F9F, opacity: 0.6))
        }
        h.oval(8 + look * 1.3, -70, 3.5, 2.6, Color(hex: 0xE39F7C))
        let open = max(wave, joy)
        var mouth = Path()
        mouth.move(to: p(-1 + look, -63))
        mouth.addQuadCurve(to: p(17 + look, -63), control: p(8 + look, -54 + open * 9))
        mouth.addQuadCurve(to: p(-1 + look, -63), control: p(8 + look, -60))
        h.fill(mouth, with: .color(Color(hex: 0x7A2540)))
        h.stroke(mouth, with: .color(Color(hex: 0x8C3F4F)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

        // Hut mit Knick, die Spitze wippt im Wind
        let tip = p(-34 + flutter(1.2, 3), -152 + flutter(0.6, 5))
        var hat = Path()
        hat.move(to: p(-22, -106))
        hat.addQuadCurve(to: p(-6, -146), control: p(-18, -130))
        hat.addQuadCurve(to: tip, control: p(-14, -158))
        hat.addQuadCurve(to: p(16, -138), control: p(-2, -168))
        hat.addQuadCurve(to: p(38, -106), control: p(30, -124))
        hat.closeSubpath()
        h.fill(hat, with: .color(coat))
        h.stroke(hat, with: .color(coat), style: StrokeStyle(lineWidth: 5, lineJoin: .round))
        h.shape([p(-22, -110), p(36, -110), p(32, -120), p(-19, -120)], cape, round: 4)
        h.star(12, -115, 8, sun)
        h.turned(-4, around: 8, -105).oval(0, 0, 53, 9, coat)
        h.turned(-4, around: 8, -103).oval(0, 0, 47, 4, dark)
        switch theme {
        case .christmas:
            h.turned(-4, around: 8, -106).fur(p(-42, 0), p(42, 0), 14)
            h.oval(tip.x, tip.y, 10, 10, .white)
        case .easter:
            for side in [-1.0, 1.0] {
                let ear = h.placed(12 + side * 13, -124, turn: side * 14 + 6 + sin(t * 2 + side) * 4)
                ear.oval(0, -20, 8, 23, .white)
                ear.oval(0, -18, 4, 16, Color(hex: 0xFFB3CC))
            }
        case .spring: h.flower(tip.x, tip.y, 6, 0xFFE27A); h.flower(-8, -114, 5, 0xFFFFFF, center: 0xFFC843)
        case .summer: h.flower(-8, -114, 6, 0xFFFFFF, center: 0xFFC843); h.star(tip.x, tip.y, 9, sun)
        case .autumn: h.leaf(-8, -116, 12, 0xF2B23C, turn: -0.7); h.leaf(tip.x, tip.y, 11, 0xF2B23C, turn: -1.8)
        case .halloween: h.placed(-6, -108).pumpkin(10, t, face: false); h.star(tip.x, tip.y, 9, sun, turn: sin(t * 3) * 0.4)
        case .winter, .newYear: h.star(tip.x, tip.y, 9, sun, turn: sin(t * 3) * 0.4)
        }

        // Vorderer Arm: hält den Stiel oder winkt
        func mix(_ a: CGPoint, _ b: CGPoint, _ f: Double) -> CGPoint { p(a.x + (b.x - a.x) * f, a.y + (b.y - a.y) * f) }
        let up = max(wave, joy), swing = sin(t * 9) * 13 * wave
        let elbow = mix(p(30, -8), p(50, -34), up), hand = mix(p(48, 18), p(66 + swing, -74), up)
        g.line([p(8, -34), elbow, mix(elbow, hand, 0.82)], coat, 14)
        g.oval(mix(elbow, hand, 0.8).x, mix(elbow, hand, 0.8).y, 8, 8, cream)
        if up > 0.3 {
            for i in 0..<4 {
                let a = (-90 + (Double(i) - 1.2) * 24 + swing * 1.4) * .pi / 180
                g.line([hand, p(hand.x + cos(a) * 14, hand.y + sin(a) * 14)], skin, 5.5)
            }
        }
        g.oval(hand.x, hand.y, 9, 9, skin)
    }
}
