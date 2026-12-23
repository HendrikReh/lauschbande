# Lauschbande

Private Apple-TV-App (tvOS 17+) für den Livestream „MausRadio“ des WDR. Kein Angebot des WDR.

Einhorn Tamba, Fee Lumi und die nette Hexe Krimela sind eigene Figuren, komplett im Code gezeichnet.
Tamba tanzt zu den Bässen, Krimela und ihr Kessel folgen den Stimmen, Lumi zaubert zu den hohen Tönen.
Der Regenbogen ist die Musikanzeige. Bei Pause schlafen alle ein.

![Startbildschirm: Hexe, Fee und Einhorn vor dem Regenbogen, daneben die nächsten Sendungen](docs/screenshots/start.png)

| Begrüßung | Pause | Programm |
| --- | --- | --- |
| ![Begrüßung „Hallo!“ beim Start](docs/screenshots/begruessung.png) | ![Bei Pause schlafen alle Figuren](docs/screenshots/pause.png) | ![Programmvorschau für die Woche](docs/screenshots/programm.png) |

## Namen für die Begrüßung einstellen

Beim Start begrüßt die App das Kind mit Namen, zum Beispiel „Hallo, Mia!“. Der Name steht absichtlich nicht im
Repository, sondern in der Datei `Local.xcconfig`, die Git ignoriert. Ohne diese Datei sagt die App nur „Hallo!“.

1. Im Projektordner `Local.xcconfig` anlegen oder ändern:

   ```bash
   echo 'GREETING_NAME = Mia' > Local.xcconfig
   ```

2. Die App neu bauen oder mit `./Tools/testflight.sh` neu hochladen. Der Name wird beim Bauen fest eingetragen.

Nach einem neuen Klon muss die Datei wieder angelegt werden. `Config.xcconfig` enthält nur den leeren Standardwert
und sollte nicht geändert werden, sonst landet der Name in Git.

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
3. Falls gewünscht, den [Namen für die Begrüßung](#namen-für-die-begrüßung-einstellen) einstellen.
4. `./Tools/testflight.sh` ausführen.
5. In App Store Connect unter TestFlight eine interne Gruppe mit der eigenen Apple-ID anlegen.
6. Auf dem Apple TV die App „TestFlight“ öffnen und Lauschbande installieren.

TestFlight-Builds laufen nach 90 Tagen ab. Danach Schritt 4 wiederholen.

App-Icon und Top-Shelf-Bild neu erzeugen: `./Tools/make-icons.sh`
