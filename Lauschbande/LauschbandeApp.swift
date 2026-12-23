import SwiftUI

@main
struct LauschbandeApp: App {
    @StateObject private var player = RadioPlayer()
    @StateObject private var nowPlaying = NowPlayingModel()
    @StateObject private var programme = ProgrammeModel()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environmentObject(player)
                .environmentObject(nowPlaying)
                .environmentObject(programme)
                .preferredColorScheme(.dark)
        }
    }
}
