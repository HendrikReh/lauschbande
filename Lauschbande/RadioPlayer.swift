import AVFoundation
import MediaPlayer
import SwiftUI

@MainActor
final class RadioPlayer: ObservableObject {
    enum State { case stopped, connecting, playing, offline }

    @Published private(set) var state: State = .stopped

    var wantsToPlay: Bool { state != .stopped }
    var levels: AudioLevels { engine.levels }
    /// Ohne messbaren Ton (HLS-Ersatzstream) wiegen sich die Figuren nach einem festen Takt.
    private(set) var usesFallback = false

    // Beide Adressen stehen auf https://www.ardsounds.de/radio/wdr/die-maus/
    private let engine = StreamEngine(url: URL(string: "https://wdr-diemaus-live.icecastssl.wdr.de/wdr/diemaus/live/mp3/128/stream.mp3")!)
    private let hlsURL = URL(string: "https://wdr-radio.ard-mcdn.de/wdr/radio/diemaus/hls/master.m3u8")!

    private var hlsPlayer: AVPlayer?
    private var hlsObservation: NSKeyValueObservation?
    private var hlsStatusObservation: NSKeyValueObservation?
    private var failures = 0
    private var retry: Task<Void, Never>?

    init() {
        engine.onEvent = { [weak self] event in
            Task { @MainActor in self?.handle(event) }
        }
        configureRemote()
        NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { [weak self] note in
            let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
            guard raw == AVAudioSession.InterruptionType.began.rawValue else { return }
            Task { @MainActor in self?.stop() }
        }
    }

    func toggle() { wantsToPlay ? stop() : play() }

    func play() {
        guard !wantsToPlay else { return }
        failures = 0
        state = .connecting
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default)
        try? session.setActive(true)
        engine.start()
        updateSystemInfo()
    }

    func stop() {
        retry?.cancel()
        engine.stop()
        stopFallback()
        state = .stopped
        updateSystemInfo()
    }

    private func handle(_ event: StreamEngine.Event) {
        guard wantsToPlay, !usesFallback else { return }
        switch event {
        case .buffering:
            if state != .offline { state = .connecting }
        case .playing:
            failures = 0
            state = .playing
        case .failed:
            failures += 1
            if failures >= 3 {
                startFallback()
            } else {
                state = .connecting
                scheduleRetry(after: 2) { $0.engine.start() }
            }
        }
        updateSystemInfo()
    }

    private func scheduleRetry(after seconds: Double, _ action: @escaping (RadioPlayer) -> Void) {
        retry?.cancel()
        retry = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            guard let self, !Task.isCancelled, self.wantsToPlay else { return }
            action(self)
        }
    }

    // MARK: - Ersatzweg: HLS über AVPlayer

    private func startFallback() {
        stopFallback()
        usesFallback = true
        let item = AVPlayerItem(url: hlsURL)
        let player = AVPlayer(playerItem: item)
        hlsPlayer = player
        hlsObservation = player.observe(\.timeControlStatus) { [weak self] _, _ in
            Task { @MainActor in
                guard let self, self.usesFallback, self.hlsPlayer?.timeControlStatus == .playing else { return }
                self.state = .playing
                self.updateSystemInfo()
            }
        }
        hlsStatusObservation = item.observe(\.status) { [weak self] _, _ in
            Task { @MainActor in
                guard let self, self.usesFallback, self.hlsPlayer?.currentItem?.status == .failed else { return }
                self.goOffline()
            }
        }
        player.play()
        scheduleRetry(after: 20) { if $0.state != .playing { $0.goOffline() } }
    }

    private func goOffline() {
        stopFallback()
        state = .offline
        updateSystemInfo()
        scheduleRetry(after: 8) {
            $0.failures = 0
            $0.engine.start()
        }
    }

    private func stopFallback() {
        hlsObservation = nil
        hlsStatusObservation = nil
        hlsPlayer?.pause()
        hlsPlayer = nil
        usesFallback = false
    }

    // MARK: - Fernbedienung und "Jetzt läuft"

    private func configureRemote() {
        let center = MPRemoteCommandCenter.shared()
        center.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.play() }
            return .success
        }
        for command in [center.pauseCommand, center.stopCommand] {
            command.addTarget { [weak self] _ in
                Task { @MainActor in self?.stop() }
                return .success
            }
        }
        center.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.toggle() }
            return .success
        }
    }

    private var info = NowPlaying(show: "MausRadio")

    func show(_ info: NowPlaying) {
        self.info = info
        updateSystemInfo()
    }

    private func updateSystemInfo() {
        let center = MPNowPlayingInfoCenter.default()
        guard wantsToPlay else {
            center.nowPlayingInfo = nil
            return
        }
        center.nowPlayingInfo = [
            MPMediaItemPropertyTitle: info.song ?? info.show,
            MPMediaItemPropertyArtist: info.artist ?? "MausRadio (WDR)",
            MPNowPlayingInfoPropertyIsLiveStream: true,
            MPNowPlayingInfoPropertyPlaybackRate: state == .playing ? 1.0 : 0.0,
        ]
    }
}
