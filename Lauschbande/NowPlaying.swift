import Foundation

struct NowPlaying: Equatable {
    var show: String
    var showDetail: String?
    var song: String?
    var artist: String?
}

/// Laufende Sendung und Titel aus der öffentlichen ARD-Programm-API,
/// die auch ardsounds.de für die Senderseite benutzt.
enum NowPlayingAPI {
    static let url = URL(string: "https://programm-api.ard.de/radio/api/now?ids=urn:ard:permanent-livestream:767b059329029e26")!

    private struct Program: Decodable {
        struct Clip: Decodable {
            let title: String?
            let artist: String?
            let start: String?
            let end: String?
        }
        let title: String?
        let subTitle: String?
        let clip: Clip?
    }

    static func parse(_ data: Data, now: Date) throws -> NowPlaying? {
        guard let program = try JSONDecoder().decode([Program].self, from: data).first else { return nil }
        var result = NowPlaying(show: cleanShow(program.title), showDetail: nonEmpty(program.subTitle))
        if let clip = program.clip, let title = nonEmpty(clip.title), isCurrent(clip.end, now: now) {
            result.song = title
            result.artist = nonEmpty(clip.artist).map(naturalName)
        }
        return result
    }

    private static func nonEmpty(_ s: String?) -> String? {
        guard let t = s?.trimmingCharacters(in: .whitespacesAndNewlines), !t.isEmpty else { return nil }
        return t
    }

    /// "MausRadio - Checkpod" → "Checkpod"
    static func cleanShow(_ raw: String?) -> String {
        guard let raw = nonEmpty(raw) else { return "MausRadio" }
        let prefix = "MausRadio - "
        return raw.hasPrefix(prefix) ? String(raw.dropFirst(prefix.count)) : raw
    }

    /// "Nachname, Vorname" → "Vorname Nachname"
    static func naturalName(_ raw: String) -> String {
        let parts = raw.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        return parts.count == 2 ? "\(parts[1]) \(parts[0])" : raw
    }

    /// Titel bis kurz nach ihrem Ende zeigen: der Stream hängt der API etwas hinterher.
    private static func isCurrent(_ end: String?, now: Date) -> Bool {
        guard let end else { return true }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        guard let date = f.date(from: end) else { return true }
        return date.addingTimeInterval(45) > now
    }
}

@MainActor
final class NowPlayingModel: ObservableObject {
    @Published private(set) var current = NowPlaying(show: "MausRadio")

    func poll() async {
        while !Task.isCancelled {
            await refresh()
            try? await Task.sleep(nanoseconds: 20_000_000_000)
        }
    }

    private func refresh() async {
        var request = URLRequest(url: NowPlayingAPI.url, cachePolicy: .reloadIgnoringLocalCacheData)
        request.timeoutInterval = 10
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let info = try? NowPlayingAPI.parse(data, now: Date()) else { return }
        if info != current { current = info }
    }
}
