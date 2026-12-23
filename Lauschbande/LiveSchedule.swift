import Foundation

/// Tagesaktueller Plan (etwa die nächsten zehn Stunden) aus dem Player auf kinder.wdr.de.
/// Es gibt ihn nur als HTML-Tabelle. Lässt er sich nicht lesen, greift überall der Wochenplan.
enum LiveSchedule {
    static let url = URL(string: "https://kinder.wdr.de/radio/player/maus-epg100~radioplayerjetztimprogramm.html")!

    static func parse(_ html: String, now: Date) -> [ScheduleEntry] {
        let cal = Schedule.calendar
        var day = cal.startOfDay(for: now)
        if let m = matches(#"vom (\d{2})\.(\d{2})\.(\d{4})"#, in: html).first,
           let d = Int(m[1]), let mo = Int(m[2]), let y = Int(m[3]),
           let date = cal.date(from: DateComponents(year: y, month: mo, day: d)) {
            day = date
        }
        var result: [ScheduleEntry] = []
        for chunk in html.components(separatedBy: "class=\"wdrrEpgSendung\"").dropFirst() {
            let text = decode(chunk)
            guard let start = time("sendungsstartTime", text), let stop = time("sendungsStopTime", text),
                  let raw = matches(#"<strong>([\s\S]*?)</strong>"#, in: chunk).first?[1] else { continue }
            let title = NowPlayingAPI.cleanShow(plain(raw))
            let detail = matches(#"wdrrTooltipInfo">([\s\S]*?)</span>"#, in: chunk).first.map { plain($0[1]) } ?? ""
            guard var from = cal.date(bySettingHour: start.0, minute: start.1, second: 0, of: day) else { continue }
            // Nach Mitternacht springt die Uhrzeit zurück, das Datum steht nicht dabei.
            if let last = result.last, from < last.start {
                day = cal.date(byAdding: .day, value: 1, to: day) ?? day
                from = cal.date(bySettingHour: start.0, minute: start.1, second: 0, of: day) ?? from
            }
            let end = cal.nextDate(after: from, matching: DateComponents(hour: stop.0, minute: stop.1),
                                   matchingPolicy: .nextTime)
            result.append(ScheduleEntry(start: from, end: end, title: title, detail: detail,
                                        symbol: symbol(for: title)))
        }
        return result
    }

    static func symbol(for title: String) -> String {
        let t = title.lowercased()
        for (word, symbol) in [("checkpod", "magnifyingglass"), ("morgen", "sunrise.fill"), ("mix", "music.note.list"),
                               ("charts", "chart.bar.fill"), ("hörspiel", "book.fill"), ("zum hören", "headphones"),
                               ("tiere", "pawprint.fill"), ("nico", "crown.fill"), ("weisheit", "lightbulb.fill"),
                               ("nacht", "moon.stars.fill"), ("schlaf", "moon.stars.fill"), ("beste", "star.fill")]
        where t.contains(word) { return symbol }
        return "music.note"
    }

    private static func time(_ key: String, _ text: String) -> (Int, Int)? {
        guard let m = matches("\"\(key)\":\"(\\d{1,2})\\.(\\d{2})\"", in: text).first,
              let h = Int(m[1]), let min = Int(m[2]) else { return nil }
        return (h % 24, min)
    }

    private static func plain(_ html: String) -> String {
        decode(html.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression))
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private static func decode(_ s: String) -> String {
        var out = s
        for m in matches(#"&#(\d+);"#, in: s) {
            if let n = UInt32(m[1]), let scalar = Unicode.Scalar(n) {
                out = out.replacingOccurrences(of: m[0], with: String(Character(scalar)))
            }
        }
        for (entity, char) in [("&quot;", "\""), ("&lt;", "<"), ("&gt;", ">"), ("&nbsp;", " "), ("&amp;", "&")] {
            out = out.replacingOccurrences(of: entity, with: char)
        }
        return out
    }

    private static func matches(_ pattern: String, in s: String) -> [[String]] {
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        return regex.matches(in: s, range: NSRange(s.startIndex..., in: s)).map { m in
            (0..<m.numberOfRanges).map { Range(m.range(at: $0), in: s).map { String(s[$0]) } ?? "" }
        }
    }
}

/// Tagesplan, wo vorhanden, sonst Wochenplan.
struct Programme: Equatable {
    var live: [ScheduleEntry] = []

    func entries(on day: Date) -> [ScheduleEntry] {
        let cal = Schedule.calendar
        let regular = Schedule.entries(on: day)
        guard let first = live.first?.start, let last = live.last, case let end = last.end ?? last.start else {
            return regular
        }
        return (live.filter { cal.isDate($0.start, inSameDayAs: day) }
                + regular.filter { $0.start < first || $0.start >= end }).sorted { $0.start < $1.start }
    }

    func week(from now: Date) -> [(day: Date, entries: [ScheduleEntry])] {
        Schedule.days(from: now).map { day in
            // Heute nur zeigen, was noch läuft oder kommt.
            (day, entries(on: day).filter { ($0.end ?? $0.start.addingTimeInterval(3600)) > now })
        }
    }

    func upcoming(after now: Date, limit: Int) -> [ScheduleEntry] {
        Array(week(from: now).flatMap(\.entries).filter { $0.start > now }.prefix(limit))
    }
}

@MainActor
final class ProgrammeModel: ObservableObject {
    @Published private(set) var programme = Programme()

    func poll() async {
        while !Task.isCancelled {
            let ok = await refresh()
            try? await Task.sleep(nanoseconds: (ok ? 1800 : 60) * 1_000_000_000)
        }
    }

    private func refresh() async -> Bool {
        var request = URLRequest(url: LiveSchedule.url, cachePolicy: .reloadIgnoringLocalCacheData)
        request.timeoutInterval = 10
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200 else { return false }
        let live = LiveSchedule.parse(String(decoding: data, as: UTF8.self), now: Date())
        guard !live.isEmpty else { return false }
        if live != programme.live { programme.live = live }
        return true
    }
}
