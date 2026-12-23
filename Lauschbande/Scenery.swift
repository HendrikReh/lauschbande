import SwiftUI

/// Himmel, Boden, Kulissen und Wetter der einzelnen Szenen.
extension StageScene {
    struct Sky { let top, bottom, far, near: Color }

    private func p(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x, y: y) }

    /// Mischt den Wert für Tag, Dämmerung und Nacht.
    func blend(_ day: Double, _ dusk: Double, _ night: Double) -> Double {
        darkness < 1 ? day + (dusk - day) * darkness : dusk + (night - dusk) * (darkness - 1)
    }

    func blend(_ day: UInt32, _ dusk: UInt32, _ night: UInt32) -> Color {
        func part(_ shift: UInt32) -> Double {
            blend(Double(day >> shift & 255), Double(dusk >> shift & 255), Double(night >> shift & 255)) / 255
        }
        return Color(.sRGB, red: part(16), green: part(8), blue: part(0), opacity: 1)
    }

    /// Farben von Gras, Sand und Bäumen, abends und nachts bläulich abgedunkelt.
    func tint(_ hex: UInt32) -> Color {
        Color(.sRGB, red: Double(hex >> 16 & 255) / 255 * blend(1, 0.92, 0.46), green: Double(hex >> 8 & 255) / 255 * blend(1, 0.79, 0.5),
              blue: Double(hex & 255) / 255 * blend(1, 0.88, 0.82), opacity: 1)
    }

    var sky: Sky {
        func make(_ top: UInt32, _ bottom: UInt32, _ far: Color, _ near: Color) -> Sky {
            Sky(top: blend(top, 0x3B2C73, 0x0D1236), bottom: blend(bottom, 0xF08A7B, 0x36418A), far: far, near: near)
        }
        switch theme {
        case .winter, .christmas, .newYear:
            return make(0x2F7FC4, 0xA9DDEB, Color(hex: 0xEAF3FF, opacity: blend(0.7, 0.7, 0.35)), blend(0xEAF3FF, 0xEAF3FF, 0xA9BCE8))
        case .halloween:
            return Sky(top: blend(0x4C68B0, 0x2C1B60, 0x140C38), bottom: blend(0xFFD9A8, 0xF0874F, 0x6A3A8C),
                       far: blend(0x9A84BE, 0x5A3A7A, 0x33245E), near: blend(0x8468AC, 0x6B4A92, 0x46337A))
        case .spring: return make(0x2F86CC, 0xCBEEFA, tint(0x9BD583), tint(0x6DBF5E))
        case .easter: return make(0x3E8FD0, 0xFFE3EC, tint(0xB4E08C), tint(0x84CC66))
        case .summer: return make(0x1677C9, 0xBDEFFA, tint(0xF9E7B4), tint(0xF4DA9A))
        case .autumn: return make(0x47729F, 0xF8DDAE, tint(0xD98E45), tint(0xC2793A))
        }
    }

    // MARK: Himmel

    func backdrop(_ g: GraphicsContext, dances: Bool) {
        let t = pose.time, sky = self.sky
        let full = CGRect(x: -200, y: 0, width: 2320, height: 1080)   // Rand für das Top-Shelf-Bild
        g.fill(Path(full), with: .linearGradient(Gradient(colors: [sky.top, sky.bottom]),
                                                  startPoint: .zero, endPoint: CGPoint(x: 0, y: 800)))
        if darkness > 1 {
            for i in 0..<70 {
                let twinkle = 0.45 + 0.4 * sin(t * (0.6 + noise(i, 3)) + Double(i))
                let r = 1.5 + noise(i, 4) * 2.5
                g.oval(noise(i, 1) * 1920, noise(i, 2) * 520, r, r, .white.opacity(max(0.1, twinkle) * (darkness - 1)))
            }
        }
        // Die Sonne sinkt und wird golden. Der Mond schiebt sich über sie und steigt wieder auf. So bleibt die Scheibe
        // immer deckend und der dunkle Himmel scheint nicht hindurch.
        let place = dances ? p(1700, 170) : p(1235, 150), spot = p(place.x, place.y + min(darkness, 2 - darkness) * 36)
        let moonlight = min(1, max(0, (darkness - 1.25) / 0.35))
        if moonlight < 1 { sun(g, spot, theme == .summer ? 74 : 58, rays: 1 - moonlight) }
        if moonlight > 0 {
            var disc = g
            disc.opacity = moonlight
            moon(disc, spot, theme == .halloween ? 92 : theme == .summer ? blend(74, 74, 58) : 58)
        }

        switch theme {
        case .winter, .christmas: break
        case .newYear: fireworks(g)
        case .halloween:
            for i in 0..<5 {
                let x = (noise(i, 31) * 2100 + t * (28 + noise(i, 32) * 22)).truncatingRemainder(dividingBy: 2100) - 90
                bat(g.placed(x, 120 + noise(i, 33) * 260 + sin(t * 1.3 + Double(i)) * 22, scale: 0.7 + noise(i, 34) * 0.5), t + Double(i))
            }
        case .spring, .easter, .summer, .autumn:
            for i in 0..<4 {
                let x = (noise(i, 35) * 2500 + t * (7 + noise(i, 36) * 6)).truncatingRemainder(dividingBy: 2500) - 280
                cloud(g.placed(x, 205 + noise(i, 37) * 130,   // unter dem weißen Schriftzug
                               scale: 0.75 + noise(i, 38) * 0.6))
            }
            if theme == .autumn { kite(g.placed(dances ? 250 : 1290, dances ? 230 : 350)) }
        }
    }

    private func sun(_ g: GraphicsContext, _ at: CGPoint, _ r: Double, rays: Double) {
        let warm: Color = blend(0xFFE27A, 0xFFB83D, 0xFFA53A)
        g.oval(at.x, at.y, r * 2.3, r * 2.3, warm.opacity(blend(0, 0.13, 0.13) * rays))   // weicher Schein am Abend
        g.oval(at.x, at.y, r * 1.75, r * 1.75, warm.opacity(0.16 * rays))
        g.oval(at.x, at.y, r * 1.35, r * 1.35, warm.opacity(0.24 * rays))
        if rays > 0.05 {
            for i in 0..<12 {
                let a = Double(i) * .pi / 6 + pose.time * 0.06, end = 1.2 + 0.3 * rays
                g.line([p(at.x + cos(a) * r * 1.2, at.y + sin(a) * r * 1.2), p(at.x + cos(a) * r * end, at.y + sin(a) * r * end)], warm, r * 0.13 * rays)
            }
        }
        g.oval(at.x, at.y, r, r, warm)
    }

    private func moon(_ g: GraphicsContext, _ at: CGPoint, _ r: Double) {
        let glow = Color(hex: 0xFFF3C4)
        g.oval(at.x, at.y, r * 1.5, r * 1.5, glow.opacity(0.12))
        g.oval(at.x, at.y, r * 1.22, r * 1.22, glow.opacity(0.16))
        g.oval(at.x, at.y, r, r, glow)
        for (x, y, s) in [(-0.4, -0.3, 0.17), (0.35, 0.1, 0.22), (-0.15, 0.45, 0.13), (0.3, -0.5, 0.1)] {
            g.oval(at.x + x * r, at.y + y * r, s * r, s * r, Color(hex: 0xEBD79A, opacity: 0.7))
        }
    }

    private func cloud(_ g: GraphicsContext) {
        let color = Color.white.opacity(blend(0.8, 0.35, 0.13))
        // Eine Fläche, damit sich die durchsichtigen Kreise nicht überlagern
        var shape = Path()
        for (x, y, rx, ry) in [(-62.0, 6.0, 46.0, 28.0), (-16, -16, 52, 42), (42, -4, 50, 33), (0, 14, 92, 22)] {
            shape.addEllipse(in: CGRect(x: x - rx, y: y - ry, width: rx * 2, height: ry * 2))
        }
        g.fill(shape, with: .color(color))
    }

    private func bat(_ g: GraphicsContext, _ t: Double) {
        let color = Color(hex: 0x1E1240), flap = sin(t * 7) * 12
        for side in [-1.0, 1.0] {
            g.path(color, outline: 4) {
                $0.move(to: p(side * 8, -4))
                $0.addQuadCurve(to: p(side * 58, -14 - flap), control: p(side * 30, -30 - flap))
                $0.addQuadCurve(to: p(side * 36, 8 - flap * 0.3), control: p(side * 44, -6 - flap * 0.4))
                $0.addQuadCurve(to: p(side * 8, 12), control: p(side * 22, 2))
                $0.closeSubpath()
            }
            g.shape([p(side * 4, -12), p(side * 13, -26), p(side * 14, -8)], color, round: 4)
        }
        g.oval(0, 0, 16, 18, color)
        for side in [-1.0, 1.0] { g.oval(side * 6, -4, 4.4, 5, .white); g.oval(side * 6, -3, 2.2, 2.6, color) }
        g.curve(p(-5, 6), p(0, 11), p(5, 6), Color(hex: 0xFFB3CC), 2.4)
    }

    private func ghost(_ g: GraphicsContext, _ t: Double) {
        let white = Color(hex: 0xF7F2FF)
        g.path(white.opacity(0.94), outline: 6) {
            $0.move(to: p(-36, 40))
            $0.addLine(to: p(-36, -14))
            $0.addCurve(to: p(36, -14), control1: p(-36, -66), control2: p(36, -66))
            $0.addLine(to: p(36, 40))
            for i in 0..<3 {
                let x = 36 - Double(i) * 24
                $0.addQuadCurve(to: p(x - 24, 40), control: p(x - 12, (i.isMultiple(of: 2) ? 22 : 56) + sin(t * 2 + Double(i)) * 4))
            }
        }
        for side in [-1.0, 1.0] {
            g.line([p(side * 36, -2), p(side * 52, -16 + sin(t * 3 + side) * 7)], white.opacity(0.94), 14)
            g.oval(side * 13, -16, 6, 8, Color(hex: 0x2B2140))
            g.oval(side * 13 + 2, -19, 2, 2.6, .white)
            g.oval(side * 23, -3, 7, 4.5, Color(hex: 0xFF9FC4, opacity: 0.8))
        }
        g.smile(0, -4, 9, open: 0.2, Color(hex: 0x7A3B66))
    }

    /// Alle 1,3 Sekunden steigt eine Rakete auf und blüht langsam auf. Nichts blitzt.
    /// Am hellen Tag gibt es kein Feuerwerk, in der Dämmerung geht es los.
    private func fireworks(_ sky: GraphicsContext) {
        guard darkness > 0.6 else { return }
        var g = sky
        g.opacity = min(1, (darkness - 0.6) / 0.6)
        let palettes: [(UInt32, UInt32)] = [(0xFFD45C, 0xFFF3C4), (0xFF7DA8, 0xFFD9E8), (0x6FD6F2, 0xE2FAFF), (0x9BE57A, 0xF0FFD9), (0xB99BFF, 0xEFE6FF)]
        let every = 1.3, rise = 1.1, bloom = 3.4
        let newest = Int(pose.time / every)
        for back in 0..<4 {
            let number = newest - back
            guard number >= 0 else { continue }
            // Bei „Bewegung reduzieren“ stehen die Blüten still.
            let age = calm ? rise + bloom * 0.45 : pose.time - Double(number) * every
            let seed = calm ? back : number
            let x = [240.0, 1180, 640, 1560, 420, 960, 1340, 90][seed % 8] + (noise(seed, 41) - 0.5) * 120, y = 130 + noise(seed, 42) * 130
            let (color, light) = palettes[seed % palettes.count]
            if age < rise {
                let f = age / rise, eased = 1 - (1 - f) * (1 - f), top = 760 + (y - 760) * eased
                g.line([p(x, top), p(x, top + 46 * (1 - f) + 8)], Color(hex: light).opacity(0.7 * min(1, f * 5)), 4)
                continue
            }
            let f = (age - rise) / bloom
            guard f < 1 else { continue }
            let grow = 1 - pow(1 - f, 3), alpha = min(1, f / 0.14) * (1 - f * f), r = 120 + noise(seed, 43) * 60
            g.oval(x, y, r * grow, r * grow, Color(hex: color).opacity(alpha * 0.1))
            for ring in 0..<3 {
                let reach = r * grow * [1.0, 0.7, 0.38][ring], count = [18, 12, 7][ring]
                for i in 0..<count {
                    let a = (Double(i) + Double(ring) * 0.5) * 2 * .pi / Double(count), drop = f * f * 46
                    let px = x + cos(a) * reach, py = y + sin(a) * reach + drop
                    if ring == 0 { g.line([p(x + cos(a) * reach * 0.78, y + sin(a) * reach * 0.78 + drop * 0.7), p(px, py)], Color(hex: color).opacity(alpha * 0.7), 4) }
                    g.oval(px, py, 7.5 - Double(ring), 7.5 - Double(ring), Color(hex: ring == 1 ? light : color).opacity(alpha))
                }
            }
        }
    }

    private func kite(_ g: GraphicsContext) {
        let t = pose.time, c = g.placed(sin(t * 0.7) * 26, sin(t * 1.1) * 18, turn: 18 + sin(t * 0.9) * 8)
        var tail = Path()
        tail.move(to: p(0, 62))
        for i in 1...10 { tail.addLine(to: p(sin(t * 2.4 - Double(i) * 0.7) * 11, 62 + Double(i) * 13)) }
        c.stroke(tail, with: .color(.white.opacity(0.85)), lineWidth: 3)
        for i in [3, 6, 9] { c.placed(sin(t * 2.4 - Double(i) * 0.7) * 11, 62 + Double(i) * 13).bow(10, [0xF2B23C, 0xE8435A, 0x5DB865][i / 3 - 1]) }
        for (points, hex) in [([p(0, -62), p(44, -8), p(0, -8)], 0xE8435A), ([p(0, -62), p(-44, -8), p(0, -8)], 0xF2B23C),
                              ([p(0, 62), p(44, -8), p(0, -8)], 0x35BDF2), ([p(0, 62), p(-44, -8), p(0, -8)], 0x5DB865)] {
            c.shape(points, Color(hex: UInt32(hex)), round: 3)
        }
        for side in [-1.0, 1.0] { c.oval(side * 13, -18, 4.5, 6, Color(hex: 0x2B2140)) }
        c.curve(p(-13, 0), p(0, 14), p(13, 0), Color(hex: 0x2B2140), 4)
    }

    // MARK: Boden

    func hills(_ g: GraphicsContext) {
        let sky = self.sky
        if theme == .summer { sea(g) } else {
            g.oval(420, 1130, 980, 420, sky.far)
            g.oval(1560, 1150, 1000, 440, theme.hasSnow ? Color(hex: 0xEAF3FF, opacity: blend(0.6, 0.6, 0.28)) : sky.far)
        }
        g.oval(860, 1330, 1700, 560, sky.near)
    }

    private func sea(_ g: GraphicsContext) {
        let water = tint(0x2BA8CF), deep = tint(0x1C86B8), t = pose.time
        g.fill(Path(CGRect(x: -200, y: 660, width: 2320, height: 420)),
               with: .linearGradient(Gradient(colors: [deep, water]), startPoint: p(0, 660), endPoint: p(0, 860)))
        for i in 0..<16 {
            let x = noise(i, 51) * 2000 - 40 + sin(t * 0.5 + Double(i)) * 24, y = 684 + noise(i, 52) * 110
            g.curve(p(x - 26, y), p(x, y - 9), p(x + 26, y), .white.opacity(blend(0.5, 0.5, 0.22)), 4)
        }
        // Segelboot am Horizont
        let boat = g.placed((t * 9 + 1500).truncatingRemainder(dividingBy: 2300) - 180, 676 + sin(t * 1.2) * 3, turn: sin(t) * 2)
        boat.shape([p(-34, 0), p(34, 0), p(22, 16), p(-24, 16)], tint(0xE8435A), round: 5)
        boat.shape([p(2, -8), p(2, -74), p(36, -8)], tint(0xFFFFFF), round: 3)
        boat.shape([p(-5, -8), p(-5, -62), p(-28, -8)], tint(0xFFE27A), round: 3)
        g.oval(860, 1322, 1720, 562, .white.opacity(blend(0.8, 0.8, 0.35)))   // Brandung am Strand
    }

    // MARK: Kulissen

    /// Steht hinter den Figuren: rechts zwischen Programmkarte und Knöpfen, im Tanz an beiden Rändern.
    func props(_ g: GraphicsContext, dances: Bool) {
        let right = dances ? g.placed(1800, 850, scale: 1.05) : g.placed(1600, 836)
        let left = dances ? g.placed(120, 850, scale: 0.95) : g.placed(62, 800, scale: 0.62)
        let t = pose.time
        switch theme {
        case .winter: break
        case .christmas:
            fir(g.placed(dances ? 1660 : 1440, 806, scale: 0.62), lights: false)
            fir(right, lights: true)
            fir(left, lights: dances)
            right.placed(-104, 14).gift(66, 52, 0xD8344A, 0xFFE27A)
            right.placed(100, 18).gift(78, 60, 0x3B7FD0, 0xFFFFFF)
            right.placed(50, 26).gift(50, 38, 0x8B4FD0, 0xFFE27A)
        case .newYear:
            clock(right)
            balloons(g.placed(dances ? 1650 : 1800, 846), t)
            if dances { balloons(left, t + 2) }
            right.placed(-112, 12).gift(60, 46, 0x2FA3C7, 0xFFE27A)
        case .halloween:
            if !dances { ghost(g.placed(1450 + sin(t * 0.5) * 30, 640 + sin(t * 1.2) * 18, scale: 1.1), t) }
            ghost(g.placed(dances ? 1500 : 110 + sin(t * 0.4) * 16, 470 + sin(t * 1.1 + 2) * 22, scale: 0.85), t + 1)
            if dances { ghost(g.placed(330 + sin(t * 0.4) * 40, 400 + sin(t * 1.3) * 26, scale: 0.9), t + 3) }
            for (x, y, r) in [(-92.0, 6.0, 62.0), (74, 0, 86), (178, 14, 50)] {
                right.oval(x, y - r * 0.6, r * 1.6, r * 1.1, Color(hex: 0xFFB347, opacity: 0.13 + pose.bass * 0.1))
                right.placed(x, y).pumpkin(r, t + x)
            }
            right.placed(68, -132, turn: -6).pumpkin(48, t + 2)
            left.pumpkin(70, t + 4)
        case .easter:
            right.oval(0, 2, 104, 13, .black.opacity(0.15))
            right.basket(94)
            for (i, x) in [-168.0, -124, 118, 160, 204].enumerated() { right.egg(x, -14 + noise(i, 55) * 14, 23, i + 1, turn: (noise(i, 56) - 0.5) * 60) }
            left.basket(58)
        case .spring:
            tree(right, [0xFFB3D1, 0xFFC9DE, 0xFF9FC4], trunk: 0x8A5A44)
            if dances { tree(left, [0xFFB3D1, 0xFFC9DE, 0xFF9FC4], trunk: 0x8A5A44) }
        case .summer:
            parasol(right)
            ball(g.placed(dances ? 1650 : 1420, 850), t)
            castle(right.placed(150, 18, scale: 0.8))
            if dances { palm(left) } else { palm(g.placed(24, 800, scale: 0.8)) }
        case .autumn:
            tree(right, [0xE0702F, 0xF2A93C, 0xCF4F30], trunk: 0x6B4430)
            for (i, x) in stride(from: -150.0, through: 170, by: 16).enumerated() {
                right.leaf(x, 12 - abs(sin(Double(i) * 1.7)) * 20, 18, [0xD9532F, 0xF2B23C, 0xB5702F, 0xE0702F][i % 4], turn: Double(i) * 1.3)
            }
            mushroom(right.placed(-150, 22, scale: 1.1))
            mushroom(right.placed(-116, 30, scale: 0.75))
            umbrella(right.placed(150, -2, turn: 16))
            left.pumpkin(70, t, face: false)
        }
        meadow(g, dances: dances)
    }

    /// Blumen und Eier im Gras, Sterne im Sand
    private func meadow(_ g: GraphicsContext, dances: Bool) {
        guard theme == .spring || theme == .easter || theme == .summer else { return }
        for i in 0..<26 {
            let x = Double(i) * 76 + noise(i, 61) * 50 - 10, y = 800 + noise(i, 62) * (dances ? 230 : 56)
            switch theme {
            case .summer:
                if i.isMultiple(of: 5) { g.star(x, y + 26, 13, tint(0xFF8F6B), turn: Double(i)) }
                else if i.isMultiple(of: 3) { g.oval(x, y + 24, 8, 5, tint(0xE2BE78)) }
            case .easter where i.isMultiple(of: 3): g.egg(x, y + 8, 15, i / 3, turn: noise(i, 63) * 50 - 25)
            default: tulip(g.placed(x, y + 24, scale: 0.75 + noise(i, 64) * 0.35, turn: sin(pose.time * 1.1 + Double(i)) * 4), [0xE8435A, 0xFFD45C, 0xFF9FC4, 0xB48CFF][i % 4])
            }
        }
    }

    private func tulip(_ g: GraphicsContext, _ color: UInt32) {
        g.line([p(0, 0), p(0, -42)], tint(0x3F9A4A), 5)
        g.curve(p(0, -2), p(-15, -14), p(-14, -30), tint(0x4FAE57), 7)
        g.shape([p(-11, -46), p(-12, -66), p(-4, -57), p(0, -69), p(4, -57), p(12, -66), p(11, -46)], tint(color), round: 6)
    }

    private func fir(_ g: GraphicsContext, lights: Bool) {
        g.oval(0, 4, 96, 13, .black.opacity(0.16))
        g.line([p(0, 0), p(0, -40)], tint(0x7A4B30), 26)
        for (y, w, h) in [(-32.0, 104.0, 112.0), (-104, 82, 98), (-170, 58, 84)] {
            g.shape([p(-w, y), p(w, y), p(0, y - h)], tint(0x2C7D59), round: 16)
            g.curve(p(-w, y + 3), p(0, y + 22), p(w, y + 3), .white.opacity(blend(0.95, 0.95, 0.7)), 11)
        }
        guard lights else { return }
        for i in 0..<15 {
            let row = i / 5, f = Double(i % 5) / 4, w = [88.0, 66, 44][row], y = [-44.0, -114, -180][row]
            let x = -w + 2 * w * f, glow = 0.55 + 0.45 * sin(pose.time * 1.6 + Double(i) * 1.9)
            let color = Color(hex: [0xFFE27A, 0xFF6F7F, 0x6FD6F2, 0xFFB347][i % 4]), py = y - 8 + sin(f * .pi) * 12
            g.oval(x, py, 15, 15, color.opacity(0.28 * glow))
            g.oval(x, py, 7.5, 7.5, color)
        }
        g.oval(0, -262, 40 + pose.treble * 14, 40 + pose.treble * 14, Color(hex: 0xFFE27A, opacity: 0.22))
        g.star(0, -262, 27, Color(hex: 0xFFD45C))
    }

    /// Bahnhofsuhr mit der echten Uhrzeit
    private func clock(_ g: GraphicsContext) {
        let post = Color(hex: 0x4A5590), parts = Schedule.calendar.dateComponents([.hour, .minute], from: date)
        g.oval(0, 4, 60, 10, .black.opacity(0.2))
        g.line([p(0, 0), p(0, -160)], post, 18)
        g.line([p(-30, 0), p(30, 0)], post, 16)
        g.oval(0, -222, 82, 82, Color(hex: 0xFFC843))
        g.oval(0, -222, 70, 70, Color(hex: 0xFFF9EA))
        for i in 0..<12 {
            let a = Double(i) * .pi / 6, r = i.isMultiple(of: 3) ? 7.0 : 4
            g.oval(sin(a) * 57, -222 - cos(a) * 57, r, r, Color(hex: i == 0 ? 0xE8435A : 0x4A5590))
        }
        let minute = Double(parts.minute ?? 0) * .pi / 30, hour = (Double((parts.hour ?? 0) % 12) + Double(parts.minute ?? 0) / 60) * .pi / 6
        g.line([p(0, -222), p(sin(hour) * 32, -222 - cos(hour) * 32)], Color(hex: 0x2B2140), 9)
        g.line([p(0, -222), p(sin(minute) * 47, -222 - cos(minute) * 47)], Color(hex: 0x2B2140), 6)
        g.oval(0, -222, 7, 7, Color(hex: 0xE8435A))
    }

    private func balloons(_ g: GraphicsContext, _ t: Double) {
        for (i, (x, y)) in [(-52.0, -196.0), (46, -210), (-4, -264)].enumerated() {
            let sway = sin(t * 0.9 + Double(i)) * 9, color = Color(hex: [0xE8435A, 0x35BDF2, 0xFFC843][i])
            g.curve(p(0, 0), p(x * 0.2, y * 0.5), p(x + sway, y + 48), .white.opacity(0.7), 3)
            g.shape([p(x + sway - 6, y + 52), p(x + sway + 6, y + 52), p(x + sway, y + 42)], color, round: 3)
            g.oval(x + sway, y, 39, 47, color)
            g.oval(x + sway - 14, y - 18, 8, 13, .white.opacity(0.45))
        }
        g.placed(-17, 2).gift(34, 26, 0x8B4FD0, 0xFFE27A)
    }

    private func tree(_ g: GraphicsContext, _ colors: [UInt32], trunk: UInt32) {
        let bark = tint(trunk)
        g.oval(0, 4, 104, 13, .black.opacity(0.14))
        g.shape([p(-20, 0), p(20, 0), p(11, -150), p(-11, -150)], bark, round: 8)
        g.line([p(0, -112), p(-50, -176)], bark, 13)
        g.line([p(0, -124), p(52, -184)], bark, 13)
        let wind = sin(pose.time * 0.8) * 4
        for (i, c) in [(-88.0, -178.0, 54.0), (88, -184, 54), (-46, -222, 60), (48, -228, 60), (0, -188, 62), (0, -260, 52)].enumerated() {
            g.oval(c.0 + wind * (i.isMultiple(of: 2) ? 1 : 0.6), c.1, c.2, c.2 * 0.86, tint(colors[i % 3]))
        }
        for i in 0..<16 {
            let a = Double(i) * 2.4, r = 24 + noise(i, 71) * 92
            g.oval(cos(a) * r + wind, -208 + sin(a) * r * 0.62, 8, 8, tint(colors[(i + 1) % 3]).opacity(0.9))
        }
    }

    private func parasol(_ g: GraphicsContext) {
        g.oval(10, 6, 150, 15, .black.opacity(0.13))
        // Handtuch
        g.shape([p(-128, 8), p(74, 8), p(100, 32), p(-116, 32)], tint(0x35BDF2), round: 8)
        for x in [-88.0, -36, 16] { g.line([p(x, 8), p(x + 10, 32)], tint(0xFFFFFF), 10) }
        let c = g.placed(0, 0, turn: 7 + sin(pose.time * 0.8) * 1.2)
        c.line([p(0, 6), p(0, -262)], tint(0xFFF6EE), 10)
        for i in 0..<6 {
            let a = -150 + Double(i) * 50
            c.path(tint(i.isMultiple(of: 2) ? 0xE8435A : 0xFFFFFF)) {
                $0.move(to: p(0, -290))
                $0.addQuadCurve(to: p(a, -176), control: p(a * 0.86, -282))
                $0.addQuadCurve(to: p(a + 50, -176), control: p(a + 25, -194))
                $0.addQuadCurve(to: p(0, -290), control: p((a + 50) * 0.86, -282))
            }
        }
        c.oval(0, -292, 9, 9, tint(0xFFC843))
    }

    private func ball(_ g: GraphicsContext, _ t: Double) {
        let hop = pose.awake ? pose.bass * 46 : 0
        g.oval(0, 4, 38 - hop * 0.3, 8, .black.opacity(0.15))
        let c = g.placed(0, -36 - hop, turn: t.truncatingRemainder(dividingBy: 20) * 18)
        c.oval(0, 0, 38, 38, tint(0xFFFFFF))
        for i in 0..<3 {
            let a = Double(i) * 2 * .pi / 3
            c.path(tint([0xE8435A, 0x35BDF2, 0xFFC843][i])) {
                $0.move(to: .zero)
                $0.addArc(center: .zero, radius: 38, startAngle: .radians(a), endAngle: .radians(a + .pi / 3), clockwise: false)
                $0.closeSubpath()
            }
        }
        c.oval(0, 0, 8, 8, tint(0xFFFFFF))
    }

    private func castle(_ g: GraphicsContext) {
        let sand = tint(0xE2B565), dark = tint(0xC4954A)
        g.shape([p(-70, 0), p(70, 0), p(58, -48), p(-58, -48)], sand, round: 8)
        for (x, h) in [(-50.0, 92.0), (0, 122), (50, 92)] {
            g.shape([p(x - 20, -30), p(x + 20, -30), p(x + 17, -h), p(x - 17, -h)], sand, round: 4)
            for d in [-13.0, 0, 13] { g.line([p(x + d, -h), p(x + d, -h - 8)], sand, 8) }
            g.oval(x, -h + 24, 5, 8, dark)
        }
        g.path(dark) { $0.addArc(center: p(0, -2), radius: 17, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false) }
        g.line([p(0, -128), p(0, -164)], tint(0x8A5230), 4)
        g.shape([p(2, -164), p(30, -154), p(2, -144)], tint(0xE8435A), round: 3)
    }

    private func palm(_ g: GraphicsContext) {
        let sway = sin(pose.time * 0.8) * 5
        for i in 0..<9 {
            let f = Double(i) / 8
            g.oval(24 * sin(f * 1.6), -f * 236, 17 - f * 5, 18, tint(i.isMultiple(of: 2) ? 0xA8703C : 0x96602F))
        }
        for (i, a) in [-168.0, -140, -100, -62, -28, 4].enumerated() {
            let r = a * .pi / 180, x = 24 + cos(r) * 128 + sway, y = -240 + sin(r) * 62 + abs(cos(r)) * 46
            g.curve(p(24, -240), p(24 + cos(r) * 74, -262 + sin(r) * 76), p(x, y), tint(i.isMultiple(of: 2) ? 0x3F9A4A : 0x57B35C), 19)
        }
        for x in [12.0, 34] { g.oval(x, -226, 11, 11, tint(0x7A4B30)) }
    }

    private func mushroom(_ g: GraphicsContext) {
        g.shape([p(-9, 0), p(9, 0), p(7, -30), p(-7, -30)], tint(0xFFF3DC), round: 8)
        g.path(tint(0xE8435A), outline: 5) {
            $0.move(to: p(-32, -28))
            $0.addCurve(to: p(32, -28), control1: p(-30, -72), control2: p(30, -72))
            $0.closeSubpath()
        }
        for (x, y, r) in [(-15.0, -40.0, 5.0), (4, -50, 6), (17, -36, 4.5)] { g.oval(x, y, r, r, .white) }
    }

    private func umbrella(_ g: GraphicsContext) {
        g.line([p(0, 0), p(0, -140)], tint(0x5A3522), 7)
        g.curve(p(0, 0), p(2, 18), p(18, 6), tint(0x5A3522), 7)
        for i in 0..<4 {
            let a = -92 + Double(i) * 46
            g.path(tint([0x35BDF2, 0xFFC843, 0x35BDF2, 0xFFC843][i])) {
                $0.move(to: p(0, -166))
                $0.addQuadCurve(to: p(a, -96), control: p(a * 0.86, -162))
                $0.addQuadCurve(to: p(a + 46, -96), control: p(a + 23, -110))
                $0.addQuadCurve(to: p(0, -166), control: p((a + 46) * 0.86, -162))
            }
        }
    }

    // MARK: Wetter

    /// Fällt oder flattert vor allem: Schnee, Konfetti, Blüten, Blätter, Schmetterlinge, Glühwürmchen
    func weather(_ g: GraphicsContext) {
        let t = pose.time
        func fall(_ i: Int, _ speed: Double, _ sway: Double) -> (x: Double, y: Double) {
            (noise(i, 5) * 1920 + sin(t * 0.6 + Double(i)) * sway,
             (noise(i, 6) * 1100 + t * speed).truncatingRemainder(dividingBy: 1100) - 10)
        }
        switch theme {
        case .winter, .christmas:
            for i in 0..<80 {
                let (x, y) = fall(i, 26 + noise(i, 7) * 44, 24), r = 2.5 + noise(i, 8) * 4
                g.oval(x, y, r, r, .white.opacity(0.75))
            }
        case .newYear:
            for i in 0..<56 {
                let (x, y) = fall(i, 34 + noise(i, 7) * 40, 34)
                let c = g.placed(x, y, turn: t * (40 + noise(i, 9) * 60) + Double(i) * 30)
                let size = CGRect(x: -6, y: -3.5 * abs(cos(t * 1.7 + Double(i))) - 0.8, width: 12, height: 7 * abs(cos(t * 1.7 + Double(i))) + 1.6)
                c.fill(Path(size), with: .color(Color(hex: [0xFFD45C, 0xFF7DA8, 0x6FD6F2, 0x9BE57A, 0xB99BFF][i % 5]).opacity(0.9)))
            }
        case .spring, .easter:
            for i in 0..<(theme == .spring ? 34 : 14) {
                let (x, y) = fall(i, 24 + noise(i, 7) * 26, 60)
                g.placed(x, y, turn: sin(t + Double(i)) * 70).oval(0, 0, 8, 5, Color(hex: i.isMultiple(of: 2) ? 0xFFC9DE : 0xFFFFFF).opacity(0.85))
            }
            if darkness < 1.3 { for i in 0..<4 { butterfly(g, i, t) } } else { fireflies(g, t) }
        case .summer:
            if darkness >= 1.3 { fireflies(g, t) } else {
                for i in 0..<4 { butterfly(g, i, t) }
                for i in 0..<3 {   // Möwen
                    let x = (noise(i, 81) * 2200 + t * (34 + noise(i, 82) * 16)).truncatingRemainder(dividingBy: 2200) - 120
                    let y = 130 + noise(i, 83) * 170 + sin(t * 0.7 + Double(i)) * 18, flap = sin(t * 3 + Double(i)) * 9
                    for side in [-1.0, 1.0] { g.curve(p(x, y), p(x + side * 17, y - 20 - flap), p(x + side * 36, y - 4 - flap), .white, 6) }
                }
            }
        case .autumn:
            leaves(30)
        case .halloween:
            if darkness >= 0.7 { fireflies(g, t) } else { leaves(14) }
        }
        func leaves(_ count: Int) {
            for i in 0..<count {
                let (x, y) = fall(i, 38 + noise(i, 7) * 40, 90)
                g.leaf(x, y, 10 + noise(i, 8) * 8, [0xD9532F, 0xF2B23C, 0xB5702F, 0xE0702F][i % 4], turn: sin(t * 1.2 + Double(i)) * 1.6 + Double(i))
            }
        }
    }

    private func butterfly(_ g: GraphicsContext, _ i: Int, _ t: Double) {
        let f = Double(i) * 1.7, x = 260 + Double(i) * 400 + sin(t * 0.35 + f) * 190, y = 560 + sin(t * 0.8 + f * 2) * 110
        let open = 0.35 + 0.65 * abs(sin(t * 6 + f)), color = Color(hex: [0xFFD45C, 0xFF7DA8, 0x6FC3E8, 0xB99BFF][i % 4])
        let c = g.placed(x, y, scale: 0.9, turn: sin(t * 0.8 + f) * 16)
        for side in [-1.0, 1.0] {
            c.oval(side * 13 * open, -8, 13 * open, 13, color)
            c.oval(side * 10 * open, 9, 9 * open, 9, color.opacity(0.85))
            c.oval(side * 13 * open, -8, 5 * open, 5, .white.opacity(0.8))
        }
        c.line([p(0, -12), p(0, 12)], Color(hex: 0x4A3040), 5)
    }

    private func fireflies(_ g: GraphicsContext, _ t: Double) {
        for i in 0..<18 {
            let x = noise(i, 91) * 1900 + sin(t * 0.4 + Double(i)) * 60, y = 480 + noise(i, 92) * 340 + sin(t * 0.7 + Double(i) * 2) * 34
            let glow = 0.5 + 0.5 * sin(t * 1.1 + Double(i) * 1.3)
            g.oval(x, y, 13, 13, Color(hex: 0xFFE27A, opacity: 0.22 * glow))
            g.oval(x, y, 4, 4, Color(hex: 0xFFF3B0, opacity: 0.35 + 0.6 * glow))
        }
    }
}
