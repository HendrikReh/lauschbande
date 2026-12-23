import SwiftUI

/// Farben der Figuren je Szene. Ohne Angabe gelten die Winterfarben.
struct Costume {
    // Krimela
    var robe: UInt32 = 0x5C3FA8, hat: UInt32 = 0x5C3FA8, band: UInt32 = 0xFF7DA8, robeStar: UInt32 = 0xFFC843
    var iron: UInt32 = 0x33405F, rim: UInt32 = 0x4A5A80, brew: UInt32 = 0xFF8FC0
    // Lumi
    var dress: UInt32 = 0xFF8A5C, petal: UInt32 = 0xFFB26B
    var wreath: [UInt32] = [0xFFF3F7, 0xFF7DA8, 0xFFD45C, 0xFF7DA8, 0xFFF3F7]
    var wing: UInt32 = 0xBFF3FF, wingInner: UInt32 = 0xF4D9FF, wingLow: UInt32 = 0xD9C7FF
    // Das Kind
    var kid: UInt32 = 0xE8435A, kidTrim: UInt32 = 0xFFF3DC, kidShoe: UInt32 = 0x7A4BB5
    // Die kleine Hexe
    var coat: UInt32 = 0xE0567A, coatDark: UInt32 = 0xB93A62, cape: UInt32 = 0x6A3FB5, capeLine: UInt32 = 0x8A62D6
    // Die Katze
    var collar: UInt32 = 0xE8435A

    static func of(_ theme: Theme) -> Costume {
        switch theme {
        case .winter:
            Costume()
        case .christmas:
            Costume(robe: 0x2C7D59, hat: 0xD8344A, band: 0xD8344A, iron: 0xB23145, rim: 0xFFF6EE, brew: 0xFFC9A0,
                    dress: 0xD8344A, petal: 0x3E9B6B, kid: 0xD8344A, kidTrim: 0xFFFFFF, kidShoe: 0x5A3522,
                    coat: 0xD8344A, coatDark: 0xA82438, cape: 0x2C7D59, capeLine: 0x55A982, collar: 0x2C9B62)
        case .newYear:
            Costume(robe: 0x3B3F9E, hat: 0x3B3F9E, band: 0xFFC843, brew: 0xFFE9A8,
                    dress: 0xF2B632, petal: 0xFFE27A, kid: 0x8B4FD0, kidTrim: 0xFFE27A, kidShoe: 0xFFC843,
                    coat: 0x2FA3C7, coatDark: 0x1F7C9B, cape: 0xF2B632, capeLine: 0xFFE27A, collar: 0xFFC843)
        case .halloween:
            Costume(robe: 0x4A2F86, hat: 0x3A2466, band: 0xFF8A2A, robeStar: 0xFF9F45, iron: 0xF08426, rim: 0xC9611A, brew: 0x9BE06A,
                    dress: 0x7B4BC0, petal: 0xFF9340, wreath: [0xFF9340, 0xB48CFF, 0xFF9340, 0xB48CFF, 0xFF9340],
                    wing: 0x7A56C2, wingInner: 0xA98BEA, wingLow: 0x5C3FA8, kid: 0xF5862B, kidTrim: 0x4F9A4A, kidShoe: 0x3A2466,
                    coat: 0x7B4BC0, coatDark: 0x55318F, cape: 0xF08426, capeLine: 0xFFB468, collar: 0xFF8A2A)
        case .easter:
            Costume(robe: 0x9C7BDA, hat: 0x9C7BDA, band: 0xFFE27A, robeStar: 0xFFF3DC, iron: 0x6FB4E6, rim: 0x4F92C9, brew: 0xFFE9A8,
                    dress: 0xFF9FC4, petal: 0xFFD96B, wreath: [0xFFE27A, 0xB9E6FF, 0xFFB3D1, 0xB9E6FF, 0xFFE27A],
                    kid: 0xFFCF4D, kidTrim: 0xFFFFFF, kidShoe: 0x6FC3B2,
                    coat: 0x62BFA8, coatDark: 0x3F9A85, cape: 0xFFB84D, capeLine: 0xFFD995, collar: 0x9C7BDA)
        case .spring:
            Costume(robe: 0x3F9E86, hat: 0x3F9E86, band: 0xFFE27A, robeStar: 0xFFD9E8, iron: 0xC9714B, rim: 0xA9583A, brew: 0x8A5A3C,
                    dress: 0xF76C9B, petal: 0xFFA9C6, wreath: [0xFFFFFF, 0xFFE27A, 0xFFB3D1, 0xFFE27A, 0xFFFFFF],
                    kid: 0x5DB865, kidTrim: 0xFFF3DC, kidShoe: 0xF7699A,
                    coat: 0xF0719A, coatDark: 0xCB4F79, cape: 0x6DBB5C, capeLine: 0x9ADB86, collar: 0xF7699A)
        case .summer:
            Costume(robe: 0x159AA8, hat: 0xF0CB78, band: 0xFF6F61, robeStar: 0xFFF3DC, brew: 0xFFE66B,
                    dress: 0xFF6F61, petal: 0xFFC857, wreath: [0xFF6FA5, 0xFFFFFF, 0xFF6FA5, 0xFFFFFF, 0xFF6FA5],
                    kid: 0x21A5C4, kidTrim: 0xFFFFFF, kidShoe: 0xFF6F61,
                    coat: 0xFF7A59, coatDark: 0xD95A3B, cape: 0x21A5C4, capeLine: 0x7ADBEA, collar: 0x21A5C4)
        case .autumn:
            Costume(robe: 0x8A3F5C, hat: 0xA8502C, band: 0xF2B84B, robeStar: 0xF2B84B, brew: 0xF59A3A, 
                    dress: 0xC94F37, petal: 0xF0A13C, wreath: [0xD9532F, 0xF2B23C, 0xB53A3A, 0xF2B23C, 0xD9532F],
                    kid: 0xF6C234, kidTrim: 0xFFE9A8, kidShoe: 0x2F7FB8,
                    coat: 0xB5482F, coatDark: 0x8C3322, cape: 0x4F8A57, capeLine: 0x7DB483, collar: 0xF2B84B)
        }
    }
}

/// Requisiten und Kopfbedeckungen. Bei Hüten ist der Nullpunkt die Mitte der Unterkante, Breite ca. 100 Punkte.
extension GraphicsContext {
    private func p(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x, y: y) }

    func placed(_ x: Double, _ y: Double, scale: Double = 1, turn degrees: Double = 0) -> GraphicsContext {
        var c = self
        c.translateBy(x: x, y: y)
        c.rotate(by: .degrees(degrees))
        c.scaleBy(x: scale, y: scale)
        return c
    }

    func path(_ color: Color, outline: Double = 0, _ build: (inout Path) -> Void) {
        var path = Path()
        build(&path)
        fill(path, with: .color(color))
        if outline > 0 { stroke(path, with: .color(color), style: StrokeStyle(lineWidth: outline, lineCap: .round, lineJoin: .round)) }
    }

    // MARK: Kopfbedeckungen

    func fur(_ a: CGPoint, _ b: CGPoint, _ width: Double) {
        line([a, b], .white, width)
        for i in 0...4 {
            let f = Double(i) / 4
            oval(a.x + (b.x - a.x) * f, a.y + (b.y - a.y) * f + (i.isMultiple(of: 2) ? 2 : -2), width * 0.42, width * 0.6, .white)
        }
    }

    func santaHat(_ swing: Double) {
        let red = Color(hex: 0xD8344A)
        path(red, outline: 6) {
            $0.move(to: p(-46, 0))
            $0.addCurve(to: p(74 + swing, -34), control1: p(-34, -92), control2: p(44, -96))
            $0.addQuadCurve(to: p(46, 0), control: p(46, -52))
            $0.closeSubpath()
        }
        curve(p(16, -58), p(40, -58), p(58 + swing * 0.7, -40), Color(hex: 0xA82438), 5)
        fur(p(-46, -2), p(46, -2), 22)
        oval(76 + swing, -28, 15, 15, .white)
    }

    func partyHat(_ color: UInt32, _ stripe: UInt32, _ time: Double) {
        shape([p(-32, 0), p(32, 0), p(0, -84)], Color(hex: color), round: 6)
        for i in 0..<3 {
            let y = -12 - Double(i) * 24, w = 31 * (1 + y / 84)
            curve(p(-w, y - 5), p(0, y + 7), p(w, y - 5), Color(hex: stripe), 7)
        }
        for i in 0..<7 {
            let a = Double(i) * 2 * .pi / 7 + sin(time * 2) * 0.3
            line([p(0, -86), p(cos(a) * 15, -86 + sin(a) * 15)], Color(hex: stripe), 5)
        }
    }

    func bunnyEars(_ time: Double, band: Bool = true) {
        for side in [-1.0, 1.0] {
            let ear = placed(side * 24, 0, turn: side * 13 + sin(time * 1.8 + side) * 5)
            ear.oval(0, -48, 17, 50, .white)
            ear.oval(0, -44, 8.5, 35, Color(hex: 0xFFB3CC))
        }
        if band { curve(p(-60, 14), p(0, -16), p(60, 14), Color(hex: 0xFF9FC4), 10) }
    }

    func strawHat(_ ribbon: UInt32) {
        let straw = Color(hex: 0xF0CB78), dark = Color(hex: 0xD9AC55)
        oval(0, 2, 92, 20, dark)
        oval(0, -2, 92, 19, straw)
        path(straw, outline: 6) {
            $0.move(to: p(-48, -4))
            $0.addCurve(to: p(48, -4), control1: p(-46, -72), control2: p(46, -72))
            $0.closeSubpath()
        }
        curve(p(-49, -12), p(0, 4), p(49, -12), Color(hex: ribbon), 14)
        curve(p(-24, -44), p(0, -36), p(24, -44), dark, 3)
    }

    func beanie(_ color: UInt32, _ trim: UInt32) {
        path(Color(hex: color), outline: 6) {
            $0.move(to: p(-68, 0))
            $0.addCurve(to: p(68, 0), control1: p(-64, -84), control2: p(64, -84))
            $0.closeSubpath()
        }
        for x in [-34.0, 0, 34] { curve(p(x, -8), p(x * 0.9, -34), p(x * 0.5, -54), Color(hex: trim).opacity(0.5), 5) }
        curve(p(-68, 0), p(0, -10), p(68, 0), Color(hex: trim), 20)
        oval(0, -68, 18, 17, Color(hex: trim))
    }

    func sunglasses(_ dx: Double, _ r: Double, _ frame: UInt32) {
        let color = Color(hex: frame)
        for side in [-1.0, 1.0] {
            let lens = Path(roundedRect: CGRect(x: side * dx - r, y: -r * 0.8, width: r * 2, height: r * 1.7), cornerRadius: r * 0.7)
            fill(lens, with: .color(Color(hex: 0x2B2140, opacity: 0.42)))   // Augen bleiben sichtbar, auch im Schlaf
            stroke(lens, with: .color(color), lineWidth: r * 0.24)
            line([p(side * dx - r * 0.45, -r * 0.1), p(side * dx - r * 0.1, -r * 0.45)], .white.opacity(0.75), r * 0.14)
        }
        curve(p(-dx + r, -r * 0.2), p(0, -r * 0.55), p(dx - r, -r * 0.2), color, r * 0.24)
    }

    // MARK: Um den Hals

    func scarf(_ width: Double, _ color: UInt32, _ stripe: UInt32, _ swing: Double) {
        let main = Color(hex: color), line = Color(hex: stripe)
        let end = placed(width * 0.45, 8, turn: -10 + swing)
        end.line([p(0, 0), p(0, 62)], main, 30)
        for y in [30.0, 52] { end.line([p(-13, y), p(13, y)], line, 8) }
        for x in [-10.0, 0, 10] { end.line([p(x, 76), p(x, 86)], main, 5) }
        curve(p(-width, -10), p(0, 34), p(width, -10), main, 32)
        for f in [0.2, 0.42, 0.64, 0.84] {
            let x = -width + 2 * width * f, y = -10 + 44 * 2 * f * (1 - f)
            placed(x, y, turn: (0.5 - f) * 50).line([p(0, -12), p(0, 12)], line, 8)
        }
        oval(width * 0.45, 6, 17, 15, main)
    }

    func garland(_ width: Double, _ drop: Double, _ colors: [UInt32]) {
        for i in 0..<9 {
            let f = Double(i) / 8, x = -width + 2 * width * f
            flower(x, -10 + drop * 4 * f * (1 - f), 9, colors[i % colors.count])
        }
    }

    func bow(_ size: Double, _ color: UInt32) {
        for side in [-1.0, 1.0] {
            shape([p(0, 0), p(side * size, -size * 0.6), p(side * size, size * 0.6)], Color(hex: color), round: size * 0.3)
        }
        oval(0, 0, size * 0.32, size * 0.36, Color(hex: 0xFFF3DC))
    }

    // MARK: Kleine Dinge

    func flower(_ x: Double, _ y: Double, _ r: Double, _ petal: UInt32, center: UInt32 = 0xE8783C) {
        for k in 0..<5 {
            let a = Double(k) * 2 * .pi / 5
            oval(x + cos(a) * r, y + sin(a) * r, r, r, Color(hex: petal))
        }
        oval(x, y, r * 0.67, r * 0.67, Color(hex: center))
    }

    func leaf(_ x: Double, _ y: Double, _ r: Double, _ color: UInt32, turn: Double) {
        let c = placed(x, y, turn: turn * 180 / .pi)
        c.path(Color(hex: color)) {
            $0.move(to: p(0, -r))
            $0.addQuadCurve(to: p(0, r), control: p(r * 1.15, -r * 0.1))
            $0.addQuadCurve(to: p(0, -r), control: p(-r * 1.15, -r * 0.1))
        }
        c.line([p(0, -r * 0.55), p(0, r * 1.35)], Color(hex: 0x6B3A1E, opacity: 0.55), max(1.2, r * 0.12))
    }

    func egg(_ x: Double, _ y: Double, _ r: Double, _ i: Int, turn: Double = 0) {
        let colors: [(UInt32, UInt32)] = [(0xFF8FB8, 0xFFFFFF), (0x6FC3E8, 0xFFE27A), (0xFFD45C, 0xF7699A), (0x9ADB86, 0xFFFFFF), (0xB99BFF, 0xFFE27A)]
        let (base, mark) = colors[i % colors.count]
        let c = placed(x, y, scale: r / 20, turn: turn)
        c.path(Color(hex: base)) {
            $0.move(to: p(0, -26))
            $0.addCurve(to: p(0, 22), control1: p(22, -24), control2: p(30, 22))
            $0.addCurve(to: p(0, -26), control1: p(-30, 22), control2: p(-22, -24))
        }
        switch i % 3 {
        case 0: for (x, y) in [(-9.0, -6.0), (8, -9), (0, 5), (-12, 9), (12, 8)] { c.oval(x, y, 3.6, 3.6, Color(hex: mark)) }
        case 1: c.line((0..<7).map { p(-16 + Double($0) * 5.4, $0.isMultiple(of: 2) ? 3 : -4) }, Color(hex: mark), 4)
        default: for y in [-8.0, 6] { c.curve(p(-14, y), p(0, y + 7), p(14, y), Color(hex: mark), 4.5) }
        }
        c.oval(-7, -13, 3.2, 5, .white.opacity(0.5))
    }

    /// Kürbis mit freundlichem Gesicht, Nullpunkt ist die Standfläche.
    func pumpkin(_ r: Double, _ time: Double, face: Bool = true) {
        let dark = Color(hex: 0xD9681B), light = Color(hex: 0xF58A2C), glow = Color(hex: 0xFFE27A)
        let c = placed(0, -r * 0.78, scale: r / 50)
        c.curve(p(2, -36), p(4, -50), p(14, -54), Color(hex: 0x4F8A3F), 10)
        for side in [-1.0, 1.0] { c.oval(side * 29, 0, 24, 34, dark) }
        for side in [-1.0, 1.0] { c.oval(side * 15, 1, 23, 38, light) }
        c.oval(0, 1, 17, 40, Color(hex: 0xFF9C40))
        guard face else { return }
        for side in [-1.0, 1.0] {
            c.oval(side * 17, -8, 7.5, 9.5, glow)
            c.oval(side * 17 + sin(time * 0.7) * 1.5, -6, 3.4, 4.4, Color(hex: 0x5A2A10))
            c.oval(side * 31, 4, 6, 4, Color(hex: 0xFF6F5E, opacity: 0.6))
        }
        c.path(glow) {
            $0.move(to: p(-20, 9))
            $0.addQuadCurve(to: p(20, 9), control: p(0, 16))
            $0.addQuadCurve(to: p(-20, 9), control: p(0, 38))
        }
        c.shape([p(-5, 13), p(4, 13), p(3, 18), p(-4, 18)], light, round: 2)
    }

    func gift(_ w: Double, _ h: Double, _ color: UInt32, _ ribbon: UInt32) {
        fill(Path(roundedRect: CGRect(x: -w / 2, y: -h, width: w, height: h), cornerRadius: 6), with: .color(Color(hex: color)))
        fill(Path(CGRect(x: -w * 0.09, y: -h, width: w * 0.18, height: h)), with: .color(Color(hex: ribbon)))
        fill(Path(CGRect(x: -w / 2, y: -h * 0.62, width: w, height: w * 0.16)), with: .color(Color(hex: ribbon)))
        for side in [-1.0, 1.0] { placed(side * w * 0.15, -h - w * 0.08, turn: side * 35).oval(0, 0, w * 0.17, w * 0.1, Color(hex: ribbon)) }
    }

    func lemon(_ x: Double, _ y: Double, _ r: Double, turn: Double) {
        oval(x, y, r, r, Color(hex: 0xFFC91F))
        oval(x, y, r * 0.82, r * 0.82, Color(hex: 0xFFF6C2))
        for i in 0..<6 {
            let a = Double(i) * .pi / 3 + turn
            line([p(x + cos(a) * r * 0.2, y + sin(a) * r * 0.2), p(x + cos(a) * r * 0.6, y + sin(a) * r * 0.6)], Color(hex: 0xFFDD4A), r * 0.24)
        }
    }

    /// Henkelkorb mit Ostereiern, Nullpunkt ist die Standfläche.
    func basket(_ r: Double) {
        let c = placed(0, 0, scale: r / 40)
        c.curve(p(-36, -34), p(0, -108), p(36, -34), Color(hex: 0xA8703C), 7)
        for (i, e) in [(-20.0, -40.0), (18, -42), (-1, -48)].enumerated() { c.egg(e.0, e.1, 14, i, turn: e.0) }
        c.path(Color(hex: 0xC98B4E), outline: 6) { $0.addLines([p(-38, -34), p(38, -34), p(28, -3), p(-28, -3)]); $0.closeSubpath() }
        for y in [-26.0, -13] { c.line([p(-33, y), p(33, y)], Color(hex: 0x9A6433), 4) }
        for x in [-18.0, 0, 18] { c.line([p(x, -32), p(x * 0.85, -4)], Color(hex: 0xE0A868), 4) }
    }

    /// Was über Krimelas Kessel aufsteigt.
    func bubble(_ theme: Theme, _ i: Int, _ x: Double, _ y: Double, _ r: Double, _ opacity: Double, turn: Double) {
        var c = self
        c.opacity = opacity
        switch theme {
        case .winter: oval(x, y, r, r, Color(hex: [0xFF8FC0, 0x7FE3D0, 0xFFD96B][i % 3], opacity: opacity))
        case .christmas: c.star(x, y, r * 1.2, Color(hex: [0xFFD45C, 0xFFFFFF, 0xFF8FA0][i % 3]), turn: turn)
        case .newYear: c.oval(x, y, r * 0.8, r * 0.8, Color(hex: [0xFFE27A, 0xFFFFFF, 0xFFC843][i % 3]))
        case .halloween:   // Bonbons
            let color = Color(hex: [0xFF8FC0, 0x9BE06A, 0xFFB03B][i % 3])
            let sweet = c.placed(x, y, turn: turn * 40)
            for side in [-1.0, 1.0] { sweet.shape([.zero, p(side * r * 1.9, -r * 0.7), p(side * r * 1.9, r * 0.7)], color, round: 3) }
            sweet.oval(0, 0, r, r * 0.86, color)
            sweet.curve(p(-r * 0.2, -r * 0.7), p(r * 0.4, 0), p(-r * 0.2, r * 0.7), .white, r * 0.25)
        case .easter: c.egg(x, y, r * 1.15, i, turn: turn * 30)
        case .spring: c.flower(x, y, r * 0.62, [0xFFB3D1, 0xFFFFFF, 0xFFE27A][i % 3])
        case .summer: c.lemon(x, y, r * 1.1, turn: turn)
        case .autumn: c.leaf(x, y, r * 1.3, [0xD9532F, 0xF2B23C, 0xB5702F][i % 3], turn: turn * 2)
        }
    }
}
