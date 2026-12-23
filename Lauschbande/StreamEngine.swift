import AudioToolbox
import AVFoundation

/// Spielt den offiziellen MP3-Livestream über AVAudioEngine. Der Umweg gegenüber AVPlayer
/// ist nötig, weil sich nur so der Ton messen lässt, zu dem die Figuren tanzen.
/// Alle veränderlichen Zustände gehören `queue`.
final class StreamEngine: NSObject, URLSessionDataDelegate, @unchecked Sendable {
    enum Event { case buffering, playing, failed }

    let levels = AudioLevels()
    var onEvent: ((Event) -> Void)?

    private let url: URL
    private let queue = DispatchQueue(label: "lauschbande.stream")
    private var session: URLSession?
    private var parser: AudioFileStreamID?
    private var converter: AVAudioConverter?
    private var inputFormat: AVAudioFormat?

    private let engine = AVAudioEngine()
    private let node = AVAudioPlayerNode()
    private let outputFormat = AVAudioFormat(standardFormatWithSampleRate: 48_000, channels: 2)!

    private var generation = 0
    private var active = false
    private var queuedFrames: Double = 0
    private let startThreshold = 2.0 * 48_000
    private let maxQueued = 40.0 * 48_000

    init(url: URL) {
        self.url = url
        super.init()
        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: outputFormat)
        node.installTap(onBus: 0, bufferSize: 1024, format: outputFormat) { [levels] buffer, _ in
            levels.process(buffer)
        }
        NotificationCenter.default.addObserver(
            self, selector: #selector(configurationChanged),
            name: .AVAudioEngineConfigurationChange, object: engine)
    }

    deinit { NotificationCenter.default.removeObserver(self) }

    var volume: Float {
        get { engine.mainMixerNode.outputVolume }
        set { engine.mainMixerNode.outputVolume = newValue }
    }

    func start() { queue.async { self.open() } }

    func stop() {
        queue.async {
            self.close()
            self.levels.reset()
        }
    }

    // MARK: - Verbindung

    private func open() {
        close()
        active = true
        onEvent?(.buffering)

        let context = Unmanaged.passUnretained(self).toOpaque()
        let status = AudioFileStreamOpen(context, { context, stream, property, _ in
            Unmanaged<StreamEngine>.fromOpaque(context).takeUnretainedValue().propertyFound(stream, property)
        }, { context, byteCount, packetCount, data, descriptions in
            Unmanaged<StreamEngine>.fromOpaque(context).takeUnretainedValue()
                .packetsFound(byteCount: byteCount, packetCount: packetCount, data: data, descriptions: descriptions)
        }, kAudioFileMP3Type, &parser)
        guard status == noErr else { return fail() }

        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 15
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        let delegateQueue = OperationQueue()
        delegateQueue.underlyingQueue = queue
        delegateQueue.maxConcurrentOperationCount = 1
        let session = URLSession(configuration: config, delegate: self, delegateQueue: delegateQueue)
        self.session = session
        session.dataTask(with: url).resume()
    }

    private func close() {
        generation += 1
        active = false
        session?.invalidateAndCancel()
        session = nil
        if let parser { AudioFileStreamClose(parser) }
        parser = nil
        converter = nil
        inputFormat = nil
        queuedFrames = 0
        node.stop()
        engine.stop()
    }

    private func fail() {
        guard active else { return }
        close()
        onEvent?(.failed)
    }

    @objc private func configurationChanged() {
        // z. B. HDMI-Ausgang umgeschaltet: neu verbinden, sofern gerade gespielt wird.
        queue.async { if self.active { self.open() } }
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse,
                    completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        let ok = (response as? HTTPURLResponse)?.statusCode == 200
        completionHandler(ok ? .allow : .cancel)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        guard session === self.session, let parser else { return }
        let status = data.withUnsafeBytes {
            AudioFileStreamParseBytes(parser, UInt32($0.count), $0.baseAddress, [])
        }
        if status != noErr { fail() }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard session === self.session else { return }
        fail()   // Ein Livestream endet nie von selbst.
    }

    // MARK: - Dekodieren

    private func propertyFound(_ stream: AudioFileStreamID, _ property: AudioFileStreamPropertyID) {
        guard property == kAudioFileStreamProperty_DataFormat else { return }
        var description = AudioStreamBasicDescription()
        var size = UInt32(MemoryLayout<AudioStreamBasicDescription>.size)
        guard AudioFileStreamGetProperty(stream, property, &size, &description) == noErr,
              let format = AVAudioFormat(streamDescription: &description) else { return }
        inputFormat = format
        converter = AVAudioConverter(from: format, to: outputFormat)
    }

    private func packetsFound(byteCount: UInt32, packetCount: UInt32, data: UnsafeRawPointer,
                              descriptions: UnsafeMutablePointer<AudioStreamPacketDescription>?) {
        guard active, let inputFormat, let converter, packetCount > 0, let descriptions,
              queuedFrames < maxQueued else { return }

        let largest = (0..<Int(packetCount)).map { Int(descriptions[$0].mDataByteSize) }.max() ?? 0
        guard largest > 0 else { return }
        let compressed = AVAudioCompressedBuffer(format: inputFormat, packetCapacity: packetCount,
                                                 maximumPacketSize: largest)
        guard compressed.byteCapacity >= byteCount, let target = compressed.packetDescriptions else { return }
        compressed.data.copyMemory(from: data, byteCount: Int(byteCount))
        for i in 0..<Int(packetCount) { target[i] = descriptions[i] }
        compressed.packetCount = packetCount
        compressed.byteLength = byteCount

        let ratio = outputFormat.sampleRate / inputFormat.sampleRate
        let capacity = AVAudioFrameCount(Double(packetCount) * 1152 * ratio) + 4096
        guard let pcm = AVAudioPCMBuffer(pcmFormat: outputFormat, frameCapacity: capacity) else { return }
        var delivered = false
        var error: NSError?
        converter.convert(to: pcm, error: &error) { _, status in
            if delivered {
                status.pointee = .noDataNow
                return nil
            }
            delivered = true
            status.pointee = .haveData
            return compressed
        }
        guard error == nil, pcm.frameLength > 0 else { return }
        schedule(pcm)
    }

    // MARK: - Ausgabe

    private func schedule(_ buffer: AVAudioPCMBuffer) {
        if !engine.isRunning {
            do { try engine.start() } catch { return fail() }
        }
        let frames = Double(buffer.frameLength)
        let scheduledGeneration = generation
        queuedFrames += frames
        node.scheduleBuffer(buffer, completionCallbackType: .dataConsumed) { [weak self] _ in
            guard let self else { return }
            self.queue.async {
                guard self.generation == scheduledGeneration else { return }
                self.queuedFrames -= frames
                if self.queuedFrames <= 0, self.node.isPlaying {
                    self.node.pause()
                    self.onEvent?(.buffering)
                }
            }
        }
        if !node.isPlaying, queuedFrames >= startThreshold {
            node.play()
            onEvent?(.playing)
        }
    }
}
