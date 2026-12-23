import Foundation

/// Tag und Nacht nach dem Sonnenstand in Köln, wo das MausRadio herkommt: im Winter früh dunkel, im Sommer lange hell.
enum Daylight {
    /// 0 = Tag, 1 = Dämmerung, 2 = Nacht, dazwischen fließend
    static func darkness(at date: Date) -> Double {
        let height = sunHeight(at: date)
        return height > -1 ? min(1, max(0, (6 - height) / 7)) : min(2, 1 + (-1 - height) / 7)
    }

    /// Höhe der Sonne über dem Horizont in Grad, auf etwa ein Grad genau
    static func sunHeight(at date: Date) -> Double {
        let days = date.timeIntervalSince1970 / 86_400 - 10_957.5   // Tage seit dem 1.1.2000, 12 Uhr UTC
        let rad = Double.pi / 180
        let anomaly = (357.529 + 0.98560028 * days) * rad, mean = 280.459 + 0.98564736 * days
        let along = (mean + 1.915 * sin(anomaly) + 0.02 * sin(2 * anomaly)) * rad, tilt = 23.437 * rad
        let up = asin(sin(tilt) * sin(along)), right = atan2(cos(tilt) * sin(along), cos(along))
        let sidereal = (280.46062 + 360.98564737 * days + 6.96) * rad, latitude = 50.94 * rad
        return asin(sin(latitude) * sin(up) + cos(latitude) * cos(up) * cos(sidereal - right)) / rad
    }

    /// Zum Testen: Startargument `-StageHour 22.5` zeigt die Bühne wie um halb elf abends.
    private static let testHour = UserDefaults.standard.object(forKey: "StageHour").map { _ in UserDefaults.standard.double(forKey: "StageHour") }

    /// Zum Testen: Mit dem Startargument `-StageDate 2027-03-28T14:30` läuft die Uhr der Bühne ab diesem Zeitpunkt.
    private static let testShift: TimeInterval = {
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.timeZone = Schedule.calendar.timeZone
        format.dateFormat = "yyyy-MM-dd'T'HH:mm"
        return UserDefaults.standard.string(forKey: "StageDate").flatMap(format.date)?.timeIntervalSinceNow ?? 0
    }()

    static func stageDate(_ real: Date) -> Date {
        let now = real.addingTimeInterval(testShift)
        return testHour.map { Schedule.calendar.startOfDay(for: now).addingTimeInterval($0 * 3600) } ?? now
    }
}
