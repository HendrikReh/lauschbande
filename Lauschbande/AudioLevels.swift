import Accelerate
import AVFoundation

/// Misst das tatsächlich gespielte Audio. Wird vom Audio-Thread beschrieben
/// und von der Zeichenroutine bei jedem Bild gelesen.
final class AudioLevels: @unchecked Sendable {
    static let bandCount = 14

    struct Snapshot {
        var bands = [Float](repeating: 0, count: AudioLevels.bandCount)
        var bass: Double { avg(0, 4) }
        var mid: Double { avg(4, 9) }
        var treble: Double { avg(9, AudioLevels.bandCount) }
        private func avg(_ a: Int, _ b: Int) -> Double { Double(bands[a..<b].reduce(0, +)) / Double(b - a) }
    }

    private let lock = NSLock()
    private var snapshot = Snapshot()
    private var peaks = [Float](repeating: 0.02, count: AudioLevels.bandCount)

    private let size = 1024
    private let log2n: vDSP_Length = 10
    private let setup = vDSP_create_fftsetup(10, FFTRadix(kFFTRadix2))!
    private var window = [Float](repeating: 0, count: 1024)

    init() { vDSP_hann_window(&window, 1024, Int32(vDSP_HANN_NORM)) }
    deinit { vDSP_destroy_fftsetup(setup) }

    var current: Snapshot {
        lock.lock(); defer { lock.unlock() }
        return snapshot
    }

    func reset() {
        lock.lock(); defer { lock.unlock() }
        snapshot = Snapshot()
    }

    /// Nur vom Tap aufrufen (immer derselbe serielle Aufrufer).
    func process(_ buffer: AVAudioPCMBuffer) {
        guard let channel = buffer.floatChannelData?[0], Int(buffer.frameLength) >= size else { return }
        var input = [Float](repeating: 0, count: size)
        vDSP_vmul(channel, 1, window, 1, &input, 1, vDSP_Length(size))

        let half = size / 2
        var real = [Float](repeating: 0, count: half)
        var imag = [Float](repeating: 0, count: half)
        var magnitudes = [Float](repeating: 0, count: half)
        real.withUnsafeMutableBufferPointer { r in
            imag.withUnsafeMutableBufferPointer { i in
                var split = DSPSplitComplex(realp: r.baseAddress!, imagp: i.baseAddress!)
                input.withUnsafeBytes {
                    vDSP_ctoz($0.bindMemory(to: DSPComplex.self).baseAddress!, 2, &split, 1, vDSP_Length(half))
                }
                vDSP_fft_zrip(setup, &split, 1, log2n, FFTDirection(FFT_FORWARD))
                split.imagp[0] = 0
                vDSP_zvabs(&split, 1, &magnitudes, 1, vDSP_Length(half))
            }
        }

        // Logarithmische Bänder von ca. 45 Hz bis 12 kHz
        let hzPerBin = Float(buffer.format.sampleRate) / Float(size)
        var fresh = [Float](repeating: 0, count: Self.bandCount)
        for b in 0..<Self.bandCount {
            let lo = 45 * powf(12_000 / 45, Float(b) / Float(Self.bandCount))
            let hi = 45 * powf(12_000 / 45, Float(b + 1) / Float(Self.bandCount))
            let from = max(1, Int(lo / hzPerBin))
            let to = min(half, max(from + 1, Int(hi / hzPerBin)))
            fresh[b] = magnitudes[from..<to].max() ?? 0
        }

        lock.lock(); defer { lock.unlock() }
        for b in 0..<Self.bandCount {
            // Automatische Aussteuerung je Band: leise Sprache bewegt die Figuren genauso wie Musik.
            peaks[b] = max(fresh[b], peaks[b] * 0.995, 0.5)
            let value = min(1, powf(fresh[b] / peaks[b], 0.8))
            let old = snapshot.bands[b]
            snapshot.bands[b] = value > old ? old + (value - old) * 0.65 : old + (value - old) * 0.18
        }
    }
}
