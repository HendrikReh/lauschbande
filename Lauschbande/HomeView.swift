import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var player: RadioPlayer
    @EnvironmentObject private var nowPlaying: NowPlayingModel
    @EnvironmentObject private var programme: ProgrammeModel
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsWeek = false
    @State private var showsInfo = false
    @State private var showsSettings = false
    @State private var greets = false
    @State private var greetingRound = 0
    @State private var wasInBackground = false
    @State private var dances = false
    @State private var remoteUse = 0
    @State private var types = false

    /// Nur solange Musik läuft, bleibt der Bildschirmschoner von Apple aus.
    /// Wer den Namen am iPhone tippt, drückt keine Taste der Fernbedienung: Dann wartet der Tanz.
    private var watch: DanceWatch {
        DanceWatch(remoteUse: remoteUse,
                   isOn: player.wantsToPlay && player.state != .offline && scenePhase == .active && !types)
    }

    var body: some View {
        ZStack {
            StageView(dances: dances).id(dances).transition(.opacity).ignoresSafeArea()
            VStack(spacing: 0) {
                HStack(alignment: .top) {
                    Text("Lauschbande")
                        .font(.system(size: 52, weight: .heavy, design: .rounded))
                        .shadow(color: .black.opacity(0.35), radius: 6, y: 3)
                    Spacer()
                    UpcomingCard(programme: programme.programme)
                }
                Spacer()
                HStack(spacing: 32) {
                    NowPlayingCard(info: nowPlaying.current, state: player.state)
                    Button { player.toggle() } label: {
                        Label(player.wantsToPlay ? "Pause" : "Anhören",
                              systemImage: player.wantsToPlay ? "pause.fill" : "play.fill")
                            .frame(minWidth: 230)
                    }
                    Button { showsWeek = true } label: {
                        Label("Programm", systemImage: "calendar").frame(minWidth: 230)
                    }
                    Button { showsSettings = true } label: { Image(systemName: "gearshape.fill") }
                        .accessibilityLabel("Einstellungen")
                    Button { showsInfo = true } label: { Image(systemName: "info.circle") }
                        .accessibilityLabel("Info")
                }
                .buttonStyle(StageButtonStyle())
            }
            .opacity(dances ? 0 : 1)
            .disabled(dances)
            if dances {
                DanceExit { endDance() }.ignoresSafeArea()
            }
        }
        .background(RemoteWatcher { remoteUse += 1 })
        .overlay(alignment: .topLeading) {
            if greets, !dances {
                GreetingView()
                    .frame(width: 1240)   // mittig über dem Regenbogen, links neben der Vorschau
                    .padding(.top, 90)
                    .transition(reduceMotion ? .opacity : .scale(scale: 0.4).combined(with: .opacity))
            }
        }
        .onPlayPauseCommand { player.toggle() }
        .fullScreenCover(isPresented: $showsWeek) {
            WeekView(programme: programme.programme).onPlayPauseCommand { player.toggle() }
        }
        .fullScreenCover(isPresented: $showsInfo) {
            InfoView().presentationBackground(.clear).onPlayPauseCommand { player.toggle() }
        }
        .fullScreenCover(isPresented: $showsSettings) {
            SettingsView().presentationBackground(.clear).onPlayPauseCommand { player.toggle() }
        }
        .onReceive(NotificationCenter.default.publisher(for: UITextField.textDidBeginEditingNotification)) { _ in types = true }
        .onReceive(NotificationCenter.default.publisher(for: UITextField.textDidEndEditingNotification)) { _ in types = false }
        .task(id: watch) { await waitForDance() }
        .task(id: greetingRound) { await greet() }
        .task { await nowPlaying.poll() }
        .task { await programme.poll() }
        .onAppear { player.play() }
        .onChange(of: nowPlaying.current) { _, info in player.show(info) }
        .onChange(of: scenePhase) { _, phase in
            // tvOS lässt Apps im Hintergrund stehen: auch beim Zurückkommen begrüßen.
            if phase == .background { wasInBackground = true }
            if phase == .active, wasInBackground {
                wasInBackground = false
                greetingRound += 1
            }
        }
    }

    private func waitForDance() async {
        UIApplication.shared.isIdleTimerDisabled = watch.isOn
        guard watch.isOn else { return endDance() }
        try? await Task.sleep(for: .seconds(DanceWatch.startsAfter))
        guard !Task.isCancelled else { return }
        showsWeek = false
        showsInfo = false
        showsSettings = false
        withAnimation(.easeInOut(duration: 1.2)) { dances = true }
        // Schläft das Kind ein, soll das Apple TV irgendwann trotzdem ausgehen dürfen.
        try? await Task.sleep(for: .seconds(DanceWatch.restsAfter))
        guard !Task.isCancelled else { return }
        UIApplication.shared.isIdleTimerDisabled = false
    }

    private func endDance() {
        guard dances else { return }
        withAnimation(.easeInOut(duration: 0.5)) { dances = false }
    }

    private func greet() async {
        greets = false
        try? await Task.sleep(nanoseconds: 500_000_000)
        guard !Task.isCancelled else { return }
        withAnimation(.spring(duration: 0.6, bounce: 0.45)) { greets = true }
        try? await Task.sleep(nanoseconds: UInt64(Greeting.seconds * 1_000_000_000))
        guard !Task.isCancelled else { return }
        withAnimation(.easeIn(duration: 0.35)) { greets = false }
    }
}

struct StageButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { Face(configuration: configuration) }

    /// Der Systemstil ist ohne Fokus weiß und auf dem Schnee nicht lesbar.
    private struct Face: View {
        let configuration: Configuration
        @Environment(\.isFocused) private var isFocused

        var body: some View {
            configuration.label
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundStyle(isFocused ? Color(hex: 0x141A3C) : .white)
                .padding(.horizontal, 30).padding(.vertical, 24)
                .background(isFocused ? Color(hex: 0xFFD45C) : Color(hex: 0x141A3C, opacity: 0.88), in: Capsule())
                .shadow(color: .black.opacity(isFocused ? 0.35 : 0), radius: 14, y: 8)
                .scaleEffect(configuration.isPressed ? 0.96 : (isFocused ? 1.07 : 1))
                .animation(.easeOut(duration: 0.15), value: isFocused)
        }
    }
}

private struct NowPlayingCard: View {
    let info: NowPlaying
    let state: RadioPlayer.State

    private var status: (text: String, color: Color) {
        switch state {
        case .playing: ("LIVE", Color(hex: 0xFF4D6D))
        case .connecting: ("Verbinde …", Color(hex: 0x8A6A00))
        case .offline: ("Kein Internet? Ich versuche es weiter …", Color(hex: 0x9C3A1E))
        case .stopped: ("Pssst, alle schlafen", Color(hex: 0x4C5B9A))
        }
    }

    private var second: String? {
        guard info.song != nil else { return info.showDetail }
        return [info.artist, info.show].compactMap { $0 }.joined(separator: "  ·  ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(status.text)
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .padding(.horizontal, 16).padding(.vertical, 5)
                .background(status.color, in: Capsule())
            Text(info.song ?? info.show)
                .font(.system(size: 44, weight: .heavy, design: .rounded))
                .lineLimit(1).minimumScaleFactor(0.6)
            if let second {
                Text(second)
                    .font(.system(size: 28, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.85)).lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 34).padding(.vertical, 22)
        .background(Color(hex: 0x141A3C, opacity: 0.88), in: RoundedRectangle(cornerRadius: 34))
        .accessibilityElement(children: .combine)
    }
}

struct UpcomingCard: View {
    let programme: Programme

    var body: some View {
        TimelineView(.everyMinute) { timeline in
            VStack(alignment: .leading, spacing: 22) {
                HStack {
                    Text("Bald kommt")
                    Spacer()
                    Text(Schedule.timeText(timeline.date)).monospacedDigit()
                }
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                ForEach(programme.upcoming(after: timeline.date, limit: 4)) { entry in
                    HStack(spacing: 18) {
                        Image(systemName: entry.symbol)
                            .font(.system(size: 30)).frame(width: 46)
                            .foregroundStyle(Color(hex: 0xFFD166))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.title).font(.system(size: 28, weight: .bold, design: .rounded))
                                .lineLimit(1).minimumScaleFactor(0.7)
                            Text("\(Schedule.dayText(entry.start, now: timeline.date)), \(Schedule.timeText(entry.start)) Uhr")
                                .font(.system(size: 24, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.8))
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(30)
            .frame(width: 470, alignment: .leading)
            .background(Color(hex: 0x141A3C, opacity: 0.88), in: RoundedRectangle(cornerRadius: 34))
        }
    }
}

struct WeekView: View {
    let programme: Programme
    @FocusState private var focused: Date?

    var body: some View {
        let now = Date()
        ZStack {
            LinearGradient(colors: [Color(hex: 0x1B2357), Color(hex: 0x4A3A8C)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(alignment: .leading, spacing: 24) {
                Text("Das kommt diese Woche")
                    .font(.system(size: 56, weight: .heavy, design: .rounded))
                ScrollView(.horizontal) {
                    HStack(alignment: .top, spacing: 36) {
                        ForEach(programme.week(from: now), id: \.day) { item in
                            DayCard(day: item.day, entries: item.entries, now: now, isFocused: focused == item.day)
                                .focusable()
                                .focused($focused, equals: item.day)
                        }
                    }
                    .padding(.vertical, 30).padding(.horizontal, 20)
                }
                .scrollClipDisabled()
                Text("Die nächsten Stunden kommen direkt vom WDR. Für die Tage danach siehst du die festen Sendungen der Woche.")
                    .font(.system(size: 26, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
    }
}

private struct DayCard: View {
    let day: Date
    let entries: [ScheduleEntry]
    let now: Date
    let isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 0) {
                Text(Schedule.dayText(day, now: now)).font(.system(size: 38, weight: .heavy, design: .rounded))
                Text(Schedule.format(day, "d. MMMM")).font(.system(size: 26, weight: .medium, design: .rounded))
                    .opacity(0.75)
            }
            VStack(alignment: .leading, spacing: 14) {
                ForEach(entries) { entry in
                    HStack(alignment: .firstTextBaseline, spacing: 16) {
                        Text(Schedule.timeText(entry.start)).monospacedDigit()
                            .foregroundStyle(isFocused ? Color(hex: 0x9A2E5B) : Color(hex: 0xFFD166))
                        VStack(alignment: .leading, spacing: 0) {
                            Text(entry.title).lineLimit(1).minimumScaleFactor(0.75)
                            // Der volle Tagesplan von heute braucht den Platz für die Titel.
                            if entries.count <= 7, !entry.detail.isEmpty {
                                Text(entry.detail).font(.system(size: 23, weight: .medium, design: .rounded))
                                    .opacity(0.75).lineLimit(1)
                            }
                        }
                    }
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                }
            }
            Spacer(minLength: 0)
        }
        .padding(30)
        .frame(width: 520, height: 690, alignment: .topLeading)
        .foregroundStyle(isFocused ? Color(hex: 0x1B2357) : .white)
        .background(isFocused ? Color(hex: 0xFFF6E5) : Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 34))
        .scaleEffect(isFocused ? 1.04 : 1)
        .animation(.easeOut(duration: 0.18), value: isFocused)
        .accessibilityElement(children: .combine)
    }
}
