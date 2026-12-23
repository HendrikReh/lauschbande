import SwiftUI

@main
struct LauschbandeApp: App {
    @StateObject private var player = RadioPlayer()
    @StateObject private var nowPlaying = NowPlayingModel()
    @StateObject private var programme = ProgrammeModel()
    @StateObject private var show = ThemeShow()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(player)
                .environmentObject(nowPlaying)
                .environmentObject(programme)
                .environmentObject(show)
                .preferredColorScheme(.dark)
        }
    }
}
