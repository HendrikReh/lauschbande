# Lauschbande

**[Zur Projektseite](https://hendrikreh.github.io/lauschbande/)**

Private Apple-TV-App (tvOS 17+) für den Livestream „MausRadio“ des WDR. Kein Angebot des WDR.

Einhorn Tamba, Fee Lumi und die nette Hexe Krimela sind eigene Figuren, komplett im Code gezeichnet.
Tamba tanzt zu den Bässen, Krimela und ihr Kessel folgen den Stimmen, Lumi zaubert zu den hohen Tönen.
Der Regenbogen ist die Musikanzeige. Bei Pause schlafen alle ein.

In den Nebenrollen: Eine kleine Hexe zieht mit einer Funkelspur über den Himmel und winkt oder fliegt einen Looping.
Etwa einmal pro Minute tapst eine kleine Katze vorbei, setzt sich hin und schaut heraus. Liegt Schnee, hinterlässt
sie Pfotenspuren. Ist in tvOS „Bewegung reduzieren“ eingeschaltet, fällt der Looping weg.

![Startbildschirm: Hexe, Fee und Einhorn im Schnee vor dem Regenbogen, dazu die kleine Hexe und die nächsten Sendungen](docs/screenshots/start.png)

| Begrüßung | Pause | Programm |
| --- | --- | --- |
| ![Begrüßung „Hallo!“ beim Start](docs/screenshots/begruessung.png) | ![Bei Pause schlafen alle Figuren](docs/screenshots/pause.png) | ![Programmvorschau für die Woche](docs/screenshots/programm.png) |

## Acht Szenen

| Winter | Frühling |
| --- | --- |
| ![Winter mit Schnee](docs/screenshots/szene-winter.png) | ![Frühling mit Blüten, Tulpen und Schmetterlingen](docs/screenshots/szene-fruehling.png) |
| **Ostern** | **Sommer** |
| ![Ostern mit Hasenohren, Eiern und Körbchen](docs/screenshots/szene-ostern.png) | ![Sommer am Strand mit Sonnenschirm und Sandburg](docs/screenshots/szene-sommer.png) |
| **Herbst** | **Halloween** |
| ![Herbst mit bunten Blättern und Drachen](docs/screenshots/szene-herbst.png) | ![Halloween mit lachenden Kürbissen und freundlichen Gespenstern](docs/screenshots/szene-halloween.png) |
| **Weihnachten** | **Silvester** |
| ![Weihnachten mit Tannenbaum und Geschenken](docs/screenshots/szene-weihnachten.png) | ![Silvester mit Feuerwerk, Uhr und Luftballons](docs/screenshots/szene-silvester.png) |

Alle Figuren sind in jeder Szene dabei und passend angezogen, auch die kleine Hexe, die Katze und das Mädchen aus der
Tanzszene. Ohne Einstellung kommt die Szene, die zum Datum passt. Szenen wechseln mit einer weichen Überblendung, der
Ton läuft dabei weiter.

**Tag und Nacht:** Der Himmel folgt der Uhrzeit. Tagsüber scheint die Sonne, morgens und abends dämmert es, nachts
leuchten Mond und Sterne. Die Zeiten richten sich nach dem Sonnenstand in Köln, im Winter wird es also früher dunkel als
im Sommer. Das Feuerwerk an Silvester beginnt mit der Dämmerung. Es blüht langsam auf und blitzt nicht.

Zum Testen in Xcode gibt es Startargumente: `-ThemeChoice christmas` legt die Szene fest (weitere Werte stehen in
`Lauschbande/Theme.swift`), `-StageHour 22.5` zeigt den Himmel von 22:30 Uhr und `-ThemeAfter 10` wechselt bei
„Zufällig“ und „Der Reihe nach“ alle zehn Sekunden. `-ThemeChoice date -StageDate 2027-03-28T14:30` zeigt die Szene,
die an diesem Tag von selbst käme.

## Einstellungen

![Einstellungen mit dem Namen des Kindes, acht Szenen zur Auswahl, Passend zum Datum, Zufällig, Der Reihe nach und dem Wechsel in Minuten](docs/screenshots/einstellungen.png)

Der Zahnrad-Knopf neben „Programm“ öffnet die Einstellungen. Alles gilt sofort und wird nur auf dem Apple TV gespeichert.

- **Szene:** Eine der acht Szenen auswählen, dann bleibt sie immer an.
- **Passend zum Datum:** Das ist der Standard. Feste und Jahreszeiten kommen von selbst, der Wechsel passiert kurz
  nach Mitternacht (siehe unten).
- **Zufällig:** Die App sucht die Szenen selbst aus, nie zweimal hintereinander dieselbe.
- **Der Reihe nach:** Winter, Frühling, Ostern, Sommer, Herbst, Halloween, Weihnachten, Silvester und wieder von vorn.
- **Wechsel alle:** 1, 5, 15, 30 oder 60 Minuten. Das gilt für „Zufällig“ und „Der Reihe nach“. Auch beim Öffnen der
  App kommt dann die nächste Szene.
- **Name des Kindes:** für die [Begrüßung](#namen-für-die-begrüßung-einstellen)

So läuft das Jahr bei „Passend zum Datum“. Feste gehen vor:

| Szene | Zeitraum |
| --- | --- |
| Winter | 2. Januar bis Ende Februar |
| Frühling | März bis Mai |
| Ostern | Palmsonntag bis Ostermontag, jedes Jahr neu berechnet |
| Sommer | Juni bis August |
| Herbst | September bis November |
| Halloween | 25. bis 31. Oktober |
| Weihnachten | 1. bis 30. Dezember |
| Silvester | 31. Dezember und 1. Januar |

## Tanzszene statt Bildschirmschoner

![Tanzszene: Ein Mädchen mit braunen Zöpfen tanzt mit Einhorn, Fee und Hexe unter dem Regenbogen, die kleine Hexe und die Katze sind auch da](docs/screenshots/tanzszene.png)

Läuft Musik und niemand drückt zwei Minuten lang eine Taste, tanzt ein Mädchen mit Tamba, Lumi und Krimela im
Vollbild. Alle bewegen sich zur Musik und tauschen immer wieder die Plätze, damit sich möglichst nichts einbrennt.

- **Zurück:** OK, Zurück und die Pfeiltasten beenden den Tanz, die Musik läuft weiter. Die Pause-Taste hält auch
  die Musik an.
- **Bildschirmschoner von Apple:** tvOS erlaubt Apps keinen eigenen Bildschirmschoner für das ganze Gerät.
  Lauschbande hält ihn deshalb nur zurück, solange die App offen ist und Musik läuft. Bei Pause oder ohne Internet
  darf er wieder kommen.
- **Einschlafen:** Drei Stunden nach Beginn des Tanzes darf das Apple TV wieder von selbst ausgehen.

Die Zeiten stehen in `Lauschbande/DanceMode.swift`. Zum Testen startet `-DanceAfter 5` als Startargument in Xcode
den Tanz schon nach fünf Sekunden.

## Info-Dialog

![Info-Dialog mit Version, Git-Commit, Copyright und technischen Angaben](docs/screenshots/info.png)

Der runde ⓘ-Knopf ganz rechts zeigt Version, Git-Commit, Copyright und technische Angaben, zum Beispiel den
aktuellen Tonweg und das Apple-TV-Modell. Den Commit trägt Xcode bei jedem Build selbst ein. Gibt es Änderungen, die
noch nicht eingecheckt sind, steht „mit lokalen Änderungen“ dabei. Ohne Git steht dort „unbekannt“.

„Datenschutz“ öffnet dort die Datenschutzhinweise. Der Text steht in `Lauschbande/Datenschutz.txt` und für die Projektseite
noch einmal in `pages/datenschutz.html`.

## Namen für die Begrüßung einstellen

Beim Start begrüßt die App das Kind mit Namen, zum Beispiel „Hallo, Mia!“. Ohne Namen sagt sie nur „Hallo!“.

1. Auf dem Startbildschirm den Zahnrad-Knopf drücken.
2. „Name des Kindes“ auswählen, den Namen eintippen und mit „Fertig“ bestätigen. „Löschen“ entfernt ihn wieder.

Der neue Name gilt ab der nächsten Begrüßung, also beim nächsten Öffnen der App. Er wird nur auf dem Apple TV
gespeichert und nirgendwohin gesendet. Wird die App gelöscht, ist auch der Name weg.

Früher stand der Name als `GREETING_NAME` in `Local.xcconfig`. Diese Zeile hat keine Wirkung mehr und kann weg.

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

Voraussetzung ist ein kostenpflichtiges Apple-Entwicklerkonto.

1. In Xcode unter Settings > Accounts mit der Apple-ID des Entwicklerkontos anmelden.
2. Eine **eigene** Bundle-ID wählen. Sie muss weltweit eindeutig sein, `de.hendrikreh.lauschbande` ist bereits
   belegt. Die Bundle-ID und die eigene Team-ID (zu finden unter
   [developer.apple.com/account](https://developer.apple.com/account)) in `Local.xcconfig` eintragen:

   ```
   PRODUCT_BUNDLE_IDENTIFIER = com.example.lauschbande
   DEVELOPMENT_TEAM = ABCDE12345
   ```

3. Diese Bundle-ID im Entwicklerportal unter
   [Identifiers](https://developer.apple.com/account/resources/identifiers/list) registrieren: App IDs > App,
   „Explicit“, keine Capabilities.
4. In [App Store Connect](https://appstoreconnect.apple.com/apps) eine neue App anlegen: Plattform tvOS, die eigene
   Bundle-ID und ein noch freier Name. Die SKU ist frei wählbar.
5. `./Tools/testflight.sh` ausführen.
6. In App Store Connect unter TestFlight eine interne Gruppe anlegen und die eigene Apple-ID als Tester hinzufügen.
7. Auf dem Apple TV die App „TestFlight“ öffnen und Lauschbande installieren.
8. Falls gewünscht, in der App den [Namen für die Begrüßung](#namen-für-die-begrüßung-einstellen) einstellen.

Für eine neue Version genügt Schritt 5. Bundle-ID und Team-ID müssen dabei gleich bleiben.

TestFlight-Builds laufen nach 90 Tagen ab. Danach Schritt 5 wiederholen.

Texte, Bilder und Ablauf für eine Einreichung im App Store stehen in [docs/app-store](docs/app-store/README.md). Dafür
fehlt noch die Erlaubnis des WDR.

App-Icon und Top-Shelf-Bild neu erzeugen: `./Tools/make-icons.sh`
