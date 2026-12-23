# Lauschbande

Private Apple-TV-App (tvOS 17+) für den Livestream „MausRadio“ des WDR. Kein Angebot des WDR.

Einhorn Tamba, Fee Lumi und die nette Hexe Krimela sind eigene Figuren, komplett im Code gezeichnet.
Tamba tanzt zu den Bässen, Krimela und ihr Kessel folgen den Stimmen, Lumi zaubert zu den hohen Tönen.
Der Regenbogen ist die Musikanzeige. Bei Pause schlafen alle ein.

## Begrüßung

Beim Start sagt die App „Hallo!“. Für eine persönliche Begrüßung im Projektordner die Datei `Local.xcconfig`
anlegen. Sie bleibt lokal und wird von Git ignoriert:

```
GREETING_NAME = Name
```

## Datenquellen

| Was | Woher | Datei |
| --- | --- | --- |
| Ton | MP3-Livestream des WDR, ersatzweise HLS | `StreamEngine.swift`, `RadioPlayer.swift` |
| Laufende Sendung und Titel | ARD-Programm-API | `NowPlaying.swift` |
| Nächste ca. 10 Stunden | Player auf kinder.wdr.de (HTML) | `LiveSchedule.swift` |
| Tage danach | fester Wochenplan von wdrmaus.de, Stand 23.12.2026 | `Schedule.swift` |

Die Quellen sind nicht als Schnittstellen dokumentiert und können sich ändern. Fällt eine Programmquelle aus,
läuft der Ton weiter und die Vorschau nutzt den Wochenplan.

## Zu TestFlight hochladen

1. In Xcode unter Settings > Accounts mit der Apple-ID des Entwicklerkontos anmelden.
2. In App Store Connect eine App anlegen: Plattform tvOS, Bundle-ID `de.hendrikreh.lauschbande`.
3. `./Tools/testflight.sh` ausführen.
4. In App Store Connect unter TestFlight eine interne Gruppe mit der eigenen Apple-ID anlegen.
5. Auf dem Apple TV die App „TestFlight“ öffnen und Lauschbande installieren.

TestFlight-Builds laufen nach 90 Tagen ab. Danach Schritt 3 wiederholen.

App-Icon und Top-Shelf-Bild neu erzeugen: `./Tools/make-icons.sh`
