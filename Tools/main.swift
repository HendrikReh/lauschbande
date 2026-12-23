// Zeichnet App-Icon und Top-Shelf-Bilder aus denselben Figuren wie die App. Aufruf: Tools/make-icons.sh
import AppKit
import SwiftUI

@MainActor func render(_ w: Double, _ h: Double, scale: Double, opaque: Bool, _ path: String,
                       _ draw: @escaping (GraphicsContext) -> Void) {
    let r = ImageRenderer(content: Canvas { g, _ in draw(g) }.frame(width: w, height: h))
    r.scale = scale
    let image = r.cgImage!
    let context = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: (opaque ? CGImageAlphaInfo.noneSkipLast : .premultipliedLast).rawValue)!
    context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
    let png = NSBitmapImageRep(cgImage: context.makeImage()!).representation(using: .png, properties: [:])!
    try! png.write(to: URL(fileURLWithPath: path))
}

MainActor.assumeIsolated {
    let base = CommandLine.arguments[1] + "/App Icon & Top Shelf Image.brandassets"
    let pose = Pose(bass: 0.5, mid: 0.35, treble: 0.5, time: 10.2)
    let date = ISO8601DateFormatter().date(from: "2026-12-23T19:00:00Z")!

    // Icon: Entwurfsfläche 400 × 240
    let layers: [(String, (GraphicsContext) -> Void)] = [
        ("Back", { g in
            g.fill(Path(CGRect(x: 0, y: 0, width: 400, height: 240)), with: .linearGradient(
                Gradient(colors: [Color(hex: 0x3B2C73), Color(hex: 0xF08A7B)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: 240)))
            g.oval(200, 300, 330, 110, Color(hex: 0xEAF3FF))
        }),
        ("Middle", { g in
            for (x, draw) in [(88.0, Characters.krimela), (314.0, Characters.tamba)] {
                var c = g
                c.translateBy(x: x, y: 212)
                c.scaleBy(x: 0.35, y: 0.35)
                draw(c, pose)
            }
        }),
        ("Front", { g in
            var c = g
            c.translateBy(x: 200, y: 224)
            c.scaleBy(x: 0.45, y: 0.45)
            Characters.lumi(c, pose)
        }),
    ]
    for (stack, width, scales) in [("App Icon - App Store", 1280.0, [1.0]), ("App Icon", 400.0, [1.0, 2.0])] {
        for (name, draw) in layers {
            for s in scales {
                render(width, width * 0.6, scale: s, opaque: name == "Back",
                       "\(base)/\(stack).imagestack/\(name).imagestacklayer/Content.imageset/\(name)@\(Int(s))x.png") { g in
                    var c = g
                    c.scaleBy(x: width / 400, y: width / 400)
                    draw(c)
                }
            }
        }
    }
    let scene = StageScene(pose: pose, bands: (0..<AudioLevels.bandCount).map { 0.5 + 0.4 * Float(sin(Double($0) * 1.7)) }, date: date)
    for (name, width) in [("Top Shelf Image Wide", 2320.0), ("Top Shelf Image", 1920.0)] {
        for s in [1.0, 2.0] {
            render(width, 720, scale: s, opaque: true, "\(base)/\(name).imageset/shelf@\(Int(s))x.png") { g in
                var c = g
                let k = 1.42   // Ausschnitt um die drei Figuren (Mitte x = 735)
                c.scaleBy(x: k, y: k)
                c.translateBy(x: width / k / 2 - 735, y: 720 / k - 858)
                scene.draw(c)
            }
        }
    }
}
