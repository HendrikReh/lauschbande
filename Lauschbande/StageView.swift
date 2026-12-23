import SwiftUI

/// Zeichnet die ganze Bühne: Himmel, Schnee, Regenbogen und die Lauschbande.
struct StageScene {
    var pose: Pose
    var bands: [Float]
    var date: Date
    /// Bei „Bewegung reduzieren“ fliegt die Hexe ruhig geradeaus.
    var calm = false

    private struct Sky {
        let top, bottom, far, near: Color
        let night: Bool
    }

    private var sky: Sky {
        switch Schedule.calendar.component(.hour, from: date) {
        case 8..<16:
            return Sky(top: Color(hex: 0x2F7FC4), bottom: Color(hex: 0xA9DDEB), far: Color(hex: 0x7FBFA8),
                       near: Color(hex: 0x4E9C7F), night: false)
        case 6..<8, 16..<19:
            return Sky(top: Color(hex: 0x3B2C73), bottom: Color(hex: 0xF08A7B), far: Color(hex: 0x6A4C8C),
                       near: Color(hex: 0x4A3470), night: false)
        default:
            return Sky(top: Color(hex: 0x0D1236), bottom: Color(hex: 0x36418A), far: Color(hex: 0x2A3570),
                       near: Color(hex: 0x1D2654), night: true)
        }
    }

    private var winter: Bool { [12, 1, 2].contains(Schedule.calendar.component(.month, from: date)) }

    /// Reproduzierbare Pseudozufallszahl 0…1
    private func noise(_ i: Int, _ salt: Double) -> Double {
        let v = sin(Double(i) * 12.9898 + salt * 78.233) * 43758.5453
        return v - v.rounded(.down)
    }

    /// Entwurfsfläche 1920 × 1080
    func draw(_ g: GraphicsContext) {
        let t = pose.time
        backdrop(g)
        rainbow(g, center: CGPoint(x: 720, y: 850))
        hills(g)
        if pose.awake {
            notes(g, t)
            // Eine zweite Hexe zieht ab und zu ihre Runde, zwei kleine Feen flattern mit.
            witch(g, height: 288, size: 0.86)   // Hut bleibt unter dem Schriftzug
            for (i, x) in [500.0, 965].enumerated() {
                var c = g
                let f = Double(i) * 2.4
                c.translateBy(x: x + sin(t * 0.8 + f) * 34, y: 440 + sin(t * 1.3 + f) * 28)
                c.scaleBy(x: i == 0 ? 0.3 : -0.3, y: 0.3)
                var small = pose
                small.time += f
                Characters.lumi(c, small, shadow: false)
            }
        }

        for (x, draw) in [(300.0, Characters.krimela), (720.0, { Characters.lumi($0, $1) }), (1130.0, Characters.tamba)] {
            var c = g
            c.translateBy(x: x, y: 822)
            if !pose.awake { c.scaleBy(x: 1, y: 1 + sin(t * 1.3 + x) * 0.012) }   // ruhiges Atmen
            draw(c, pose)
        }
        if pose.awake { cat(g, ground: 824, size: 0.9) }
        if !pose.awake {
            for i in 0..<3 {
                let f = (t * 0.25 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                g.draw(Text("z").font(.system(size: 30 + f * 34, weight: .heavy, design: .rounded))
                    .foregroundColor(.white.opacity(0.9 * (1 - f))),
                       at: CGPoint(x: 850 + f * 70, y: 470 - f * 120))
            }
        }
        snowfall(g)
    }

    /// Vollbild statt Bildschirmschoner: Das Kind tanzt mit der Bande. Alles bleibt in Bewegung
    /// und die vier tauschen ständig die Plätze, damit sich auf dem Fernseher nichts einbrennt.
    func drawDance(_ base: GraphicsContext) {
        let t = pose.time
        var g = base
        g.translateBy(x: 960 + sin(t * 0.05) * 46, y: 1080)
        g.scaleBy(x: 1.08, y: 1.08)
        g.translateBy(x: -960, y: -1080 + sin(t * 0.037) * 20 + 20)
        backdrop(g)
        var arch = g
        arch.translateBy(x: 960, y: 900)
        arch.scaleBy(x: 1.3, y: 1.25)
        rainbow(arch, center: .zero)
        hills(g)
        witch(g, height: 285, size: 1.05)
        notes(g, t, width: 1580)

        for dancer in Dance.line(at: t) {
            var c = g
            c.translateBy(x: dancer.x, y: 880 + dancer.depth * 46)
            let size = 1.08 + dancer.depth * 0.1
            c.scaleBy(x: size * dancer.turn, y: size)
            var own = pose
            own.time += Double(dancer.id) * 0.4
            [Characters.krimela, { Characters.lumi($0, $1) }, Characters.child, Characters.tamba][dancer.id](c, own)
        }
        cat(g, ground: 985, size: 1.25)
        snowfall(g)
    }

    /// Die kleine Hexe und ihre Funkelspur. Die Spur folgt der Flugbahn und zeichnet so den Looping nach.
    private func witch(_ g: GraphicsContext, height: Double, size: Double) {
        let t = pose.time, step = 0.05, count = 48
        let colors: [UInt32] = [0xFFE27A, 0xFFFFFF, 0xFF9FC4, 0x9FE8FF]
        for i in 0..<count {
            let born = ((t / step).rounded(.down) - Double(i)) * step, age = (t - born) / (Double(count) * step)
            guard born >= 0 else { continue }
            let past = WitchFlight(at: born, height: height, calm: calm), number = Int(born / step + 0.5)
            // Im schnellen Looping dichter streuen, sonst reißt die Spur ab.
            guard past.joy > 0.2 || number.isMultiple(of: 3) else { continue }
            let a = past.angle * .pi / 180, back = -140 * size, down = 20 * size
            let x = past.x + cos(a) * back - sin(a) * down + (noise(number, 21) - 0.5) * 34
            let y = past.y + sin(a) * back + cos(a) * down + (noise(number, 22) - 0.5) * 34 + age * 26
            g.star(x, y, (4 + noise(number, 23) * 7) * (1 + past.joy * 0.4) * (1 - age * 0.7), Color(hex: colors[number % 4]).opacity((1 - age) * 0.95),
                   turn: t * 1.5 + Double(number))
        }
        let flight = WitchFlight(at: t, height: height, calm: calm)
        var c = g
        c.translateBy(x: flight.x, y: flight.y)
        c.rotate(by: .degrees(flight.angle))
        c.scaleBy(x: size, y: size)
        Characters.flyer(c, pose, wave: flight.wave, joy: flight.joy, winks: flight.winks)
    }

    private func cat(_ g: GraphicsContext, ground: Double, size: Double) {
        let walk = CatWalk(at: pose.time)
        if winter {
            for print in walk.prints {
                var c = g
                c.translateBy(x: print.x, y: ground + print.side * 4 * size)
                c.scaleBy(x: walk.toLeft ? -size : size, y: size * 0.6)
                let color = Color(hex: sky.night ? 0x7488C0 : 0xA9BCE0).opacity(print.strength * 0.9)
                c.oval(0, 0, 5.5, 5, color)
                for i in -1...1 { c.oval(8 - abs(Double(i)) * 2, Double(i) * 6, 2.4, 2.4, color) }
            }
        }
        guard walk.isVisible else { return }
        var c = g
        c.translateBy(x: walk.x(at: walk.distance), y: ground)
        c.scaleBy(x: walk.toLeft ? -size : size, y: size)
        Characters.cat(c, time: pose.time, distance: walk.distance, sit: walk.sit)
    }

    private func backdrop(_ g: GraphicsContext) {
        let t = pose.time, sky = self.sky
        let full = CGRect(x: -200, y: 0, width: 2320, height: 1080)   // Rand für das Top-Shelf-Bild
        g.fill(Path(full), with: .linearGradient(Gradient(colors: [sky.top, sky.bottom]),
                                                  startPoint: .zero, endPoint: CGPoint(x: 0, y: 800)))
        if sky.night {
            for i in 0..<70 {
                let twinkle = 0.45 + 0.4 * sin(t * (0.6 + noise(i, 3)) + Double(i))
                let r = 1.5 + noise(i, 4) * 2.5
                g.oval(noise(i, 1) * 1920, noise(i, 2) * 520, r, r, .white.opacity(max(0.1, twinkle)))
            }
        }
    }

    private func hills(_ g: GraphicsContext) {
        let sky = self.sky, snow = Color(hex: 0xEAF3FF)
        g.oval(420, 1130, 980, 420, winter ? snow.opacity(sky.night ? 0.35 : 0.7) : sky.far)
        g.oval(1560, 1150, 1000, 440, winter ? snow.opacity(sky.night ? 0.28 : 0.6) : sky.far)
        g.oval(860, 1330, 1700, 560, winter ? (sky.night ? Color(hex: 0xA9BCE8) : snow) : sky.near)
    }

    private func snowfall(_ g: GraphicsContext) {
        let t = pose.time
        if winter {
            for i in 0..<80 {
                let speed = 26 + noise(i, 7) * 44
                let y = (noise(i, 6) * 1100 + t * speed).truncatingRemainder(dividingBy: 1100) - 10
                let x = noise(i, 5) * 1920 + sin(t * 0.6 + Double(i)) * 24
                let r = 2.5 + noise(i, 8) * 4
                g.oval(x, y, r, r, .white.opacity(0.75))
            }
        }
    }

    /// Der Regenbogen ist die Musikanzeige: jede Farbe gehört zu zwei Frequenzbändern,
    /// tiefe Töne innen, hohe außen. Laute Töne machen den Streifen dicker und heller.
    private func rainbow(_ g: GraphicsContext, center: CGPoint) {
        let colors: [UInt32] = [0xA06BFF, 0x5B7BFF, 0x35BDF2, 0x3FD68A, 0xFFE05C, 0xFF9F45, 0xFF5D73]
        func arc(_ radius: Double) -> Path {
            var p = Path()
            p.addArc(center: center, radius: radius, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
            return p
        }
        var radius = 408.0
        for (i, hex) in colors.enumerated() {
            let level = Double(bands[i * 2] + bands[i * 2 + 1]) / 2
            let width = 22 + level * 17, color = Color(hex: hex)
            radius += width / 2
            g.stroke(arc(radius), with: .color(color.opacity(0.16 * level)), lineWidth: width + 34)
            g.stroke(arc(radius), with: .color(color.opacity(pose.awake ? 0.62 + level * 0.38 : 0.4)), lineWidth: width + 1)
            radius += width / 2
        }
    }

    private func notes(_ g: GraphicsContext, _ t: Double, width: Double = 1100) {
        let symbols = ["music.note", "sparkles", "star.fill"]
        for i in 0..<7 {
            let f = (t * 0.11 + noise(i, 11)).truncatingRemainder(dividingBy: 1)
            var c = g
            c.translateBy(x: 170 + noise(i, 12) * width + sin(t + Double(i)) * 26, y: 600 - f * 360)
            c.opacity = sin(f * .pi) * (0.25 + pose.mid * 0.6)
            c.rotate(by: .degrees(sin(t * 1.4 + Double(i)) * 14))
            c.draw(Text(Image(systemName: symbols[i % 3])).font(.system(size: 34 + noise(i, 13) * 20, weight: .bold))
                .foregroundColor(.white), at: .zero)
        }
    }
}

/// Flugbahn der kleinen Hexe: Abwechselnd winkt sie auf einem Flug und fliegt auf dem nächsten einen Looping.
struct WitchFlight {
    var x, y, angle: Double
    var wave = 0.0, joy = 0.0, winks = false

    static let speed = 62.0, width = 2500.0, radius = 88.0
    /// Die Kunststücke beginnen links von der Mitte, frei von Titel und Programmkarte.
    static let trick = 13.5, waveSeconds = 5.0, loopSeconds = 3.2

    init(at time: Double, height: Double, calm: Bool = false) {
        let crossing = Self.width / Self.speed
        let now = time.truncatingRemainder(dividingBy: crossing), loops = !calm && !Int(time / crossing).isMultiple(of: 2)
        x = now * Self.speed - 250
        y = height + sin(time * 0.9) * 26
        angle = -6 + sin(time * 1.7) * 4
        if loops {
            let f = min(1, max(0, (now - Self.trick) / Self.loopSeconds))
            // Weich in den Kreis hinein und wieder hinaus
            let turn = f * f * f * (f * (f * 6 - 15) + 10) * 2 * .pi
            x += sin(turn) * Self.radius
            y -= (1 - cos(turn)) * Self.radius
            angle -= turn * 180 / .pi
            joy = Self.fade(now - Self.trick, Self.loopSeconds + 0.8)
            y += joy * 34   // Schwung holen, damit sie oben im Bild bleibt
        } else {
            wave = Self.fade(now - Self.trick, Self.waveSeconds)
            winks = (2.2..<2.7).contains(now - Self.trick)
        }
    }

    private static func fade(_ time: Double, _ length: Double) -> Double {
        let f = max(0, min(1, min(time, length - time) / 0.5))
        return f * f * (3 - 2 * f)
    }
}

/// Reihentanz mit vier Plätzen: Alle paar Takte wechseln Nachbarn die Seite und drehen sich dabei.
enum Dance {
    struct Dancer {
        let id: Int
        let x, depth, turn: Double
    }

    static let period = 9.0, swap = 2.4
    private static let child = 2

    static func line(at time: Double) -> [Dancer] {
        let round = Int(time / period), f = min(1, time.truncatingRemainder(dividingBy: period) / swap)
        let before = order(round), after = order(round + 1), eased = f * f * (3 - 2 * f)
        return (0..<4).map { id in
            let from = Double(before.firstIndex(of: id)!), to = Double(after.firstIndex(of: id)!)
            let moves = from != to
            // Das Kind tanzt immer vorn vorbei, sonst wer nach rechts geht.
            let partner = after[Int(from)]
            let front = id == child || (partner != child && to > from)
            let depth = moves ? sin(f * .pi) * (front ? 1 : -1) : 0
            let spin = moves ? cos(eased * 2 * .pi) : 1
            return Dancer(id: id, x: 324 + (from + (to - from) * eased) * 424, depth: depth,
                          turn: abs(spin) < 0.12 ? (spin < 0 ? -0.12 : 0.12) : spin)
        }
        .sorted { $0.depth < $1.depth }
    }

    /// Abwechselnd tauschen die äußeren Paare und die beiden in der Mitte, nach acht Runden beginnt es von vorn.
    static func order(_ round: Int) -> [Int] {
        var line = [0, 1, 2, 3]
        for i in 0..<(round % 8) {
            if i.isMultiple(of: 2) { line.swapAt(0, 1); line.swapAt(2, 3) } else { line.swapAt(1, 2) }
        }
        return line
    }
}

struct StageView: View {
    var dances = false
    @EnvironmentObject private var player: RadioPlayer
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: reduceMotion ? 0.5 : 1.0 / 60)) { timeline in
            Canvas { context, size in
                var g = context
                g.scaleBy(x: size.width / 1920, y: size.height / 1080)
                let scene = scene(at: timeline.date)
                dances ? scene.drawDance(g) : scene.draw(g)
            }
        }
        .accessibilityHidden(true)
    }

    private func scene(at date: Date) -> StageScene {
        let time = date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 86_400)
        let playing = player.state == .playing
        var levels = playing ? player.levels.current : .init()
        if playing && player.usesFallback {
            levels.bands = levels.bands.indices.map { Float(0.35 + 0.3 * sin(time * 4 + Double($0) * 0.8)) }
        }
        let pose = Pose(bass: levels.bass, mid: levels.mid, treble: levels.treble,
                        time: time, awake: player.wantsToPlay)
        return StageScene(pose: pose, bands: levels.bands, date: date, calm: reduceMotion)
    }
}
