# Einreichen im App Store

> **Noch nicht einreichen.** Zuerst muss der WDR schriftlich erlauben, dass die App den Livestream, die Programmdaten
> und den Namen „MausRadio“ verwendet. Apple verlangt bei fremden Inhalten eine Erlaubnis und kann den Nachweis
> anfordern (App Review Guidelines, 5.2.2). Die Texte unten gehen davon aus, dass die Erlaubnis vorliegt.

## Ablauf

1. Schriftliche Erlaubnis des WDR als PDF sichern. Verlangt der WDR bestimmte Formulierungen, die Texte hier, den
   Hinweis im Info-Dialog (`Lauschbande/InfoView.swift`) und die Projektseite anpassen.
2. Einen Kontakt festlegen, den Eltern auch ohne GitHub-Konto erreichen, und in `Lauschbande/Datenschutz.txt`,
   `pages/datenschutz.html` und `pages/hilfe.html` eintragen.
3. Alles committen und `./Tools/testflight.sh --app-store` ausführen. Builds ohne `--app-store` sind nur für interne
   Tests markiert und lassen sich nicht einreichen.
4. In [App Store Connect](https://appstoreconnect.apple.com/apps) die Felder unten ausfüllen und die Bilder hochladen.
   Die Versionsnummer dort muss zu der des Builds passen.
5. Die Erlaubnis bei „App Review Information“ anhängen, Build auswählen und einreichen.

## App-Informationen

**Name** (höchstens 30 Zeichen)

```text name
Lauschbande
```

**Untertitel** (höchstens 30 Zeichen)

```text subtitle
Radio hören, Einhorn tanzt mit
```

| Feld | Wert |
| --- | --- |
| Hauptsprache | Deutsch |
| Kategorie | Musik, als zweite Unterhaltung |
| Made for Kids | Ja, 6 bis 8 Jahre. Nach der Freigabe lässt sich das nicht mehr ändern. |
| Inhaltsrechte | Enthält Inhalte Dritter, Rechte vorhanden (erst nach der Zusage des WDR wahr) |
| Preis | Kostenlos |
| Verfügbarkeit | nur die Länder, die der WDR erlaubt |
| Datenschutz-URL | https://hendrikreh.github.io/lauschbande/datenschutz.html |
| Datenschutztext für Apple TV | Inhalt von [`Lauschbande/Datenschutz.txt`](../../Lauschbande/Datenschutz.txt) |

## Version

**Werbetext** (höchstens 170 Zeichen)

```text promo
Neu: Acht Szenen durchs Jahr! Ostern, Halloween, Weihnachten und Silvester kommen von selbst, und die ganze Bande ist passend angezogen.
```

**Beschreibung** (höchstens 4000 Zeichen)

```text description
Die Lauschbande bringt das MausRadio des WDR auf den Fernseher. Einhorn Tamba, Hexe Krimela und Fee Lumi tanzen dazu live zur Musik.

RADIO ZUM ZUSCHAUEN
Tamba hüpft zu den Bässen, Krimela singt mit den Stimmen und Lumi zaubert zu den hohen Tönen. Der Regenbogen zeigt, was gerade klingt. Eine kleine Hexe fliegt Loopings, und ab und zu läuft eine Katze durchs Bild.

ACHT SZENEN DURCHS JAHR
Winter, Frühling, Ostern, Sommer, Herbst, Halloween, Weihnachten und Silvester kommen passend zum Datum von selbst. Der Himmel folgt der Uhrzeit: Tagsüber scheint die Sonne, nachts leuchten Mond und Sterne.

TANZEN IM VOLLBILD
Drückt niemand eine Taste, tanzt nach zwei Minuten die ganze Bande im Vollbild.

EINFACH FÜR KINDER
Die App öffnen, und das Radio spielt. Eine Taste genügt für Pause, dann schlafen alle ein. Auf Wunsch begrüßt die App dein Kind mit Namen.

GUT FÜR ELTERN
• Programmvorschau für die Woche
• Keine Werbung und keine Käufe
• Kein Benutzerkonto
• Der Name des Kindes bleibt auf dem Apple TV

Die App braucht eine Internetverbindung.

Lauschbande ist ein privates Projekt und kein Angebot des WDR. Das MausRadio ist ein Programm des WDR.
```

**Suchbegriffe** (höchstens 100 Byte, bewusst ohne „Maus“ und „WDR“, das sind fremde Marken)

```text keywords
kinderradio,kinderlieder,einhorn,fee,hexe,regenbogen,tanzen,musik,visualizer,weihnachten,hörspiel
```

| Feld | Wert |
| --- | --- |
| Support-URL | https://hendrikreh.github.io/lauschbande/hilfe.html |
| Marketing-URL | https://hendrikreh.github.io/lauschbande/ |
| Copyright | 2026 Hendrik Reh |

## Bilder

Sieben Bilder für Apple TV, 1920 × 1080, ohne Transparenz, in dieser Reihenfolge hochladen:

| Bild | Zeigt |
| --- | --- |
| ![Startbildschirm an Weihnachten](bilder/1-start.png) | 1. Startbildschirm an Weihnachten |
| ![Tanzszene im Sommer](bilder/2-sommer.png) | 2. Tanzszene im Sommer |
| ![Tanzszene an Ostern](bilder/3-ostern.png) | 3. Tanzszene an Ostern |
| ![Tanzszene an Halloween](bilder/4-halloween.png) | 4. Tanzszene an Halloween |
| ![Tanzszene an Silvester](bilder/5-silvester.png) | 5. Tanzszene an Silvester |
| ![Einstellungen](bilder/6-einstellungen.png) | 6. Einstellungen |
| ![Programmvorschau](bilder/7-programm.png) | 7. Programmvorschau |

Auf den Bildern steht kein Name eines Kindes und kein Musiktitel. Für neue Aufnahmen: Startargumente
`-ThemeChoice date -StageDate 2027-07-10T14:00 -DanceAfter 2` in Xcode, siehe [README](../../README.md#acht-szenen).

## Altersfreigabe

Vorschlag nach dem, was die App selbst zeigt: überall „Nein“ oder „Keine“, das ergibt 4+. Bitte die Fragen selbst
durchgehen. Im Radio laufen Livesendungen für Kinder, ihren Inhalt bestimmt der WDR.

- Kein freier Webzugriff, keine Nutzerinhalte, kein Chat, kein Standort, keine Werbung, keine Käufe, kein Glücksspiel
- Halloween zeigt lachende Kürbisse und freundliche Gespenster, nichts zum Gruseln

## App-Datenschutz

Vorschlag: **„Daten werden nicht erfasst“**. Name und Einstellungen bleiben auf dem Gerät, es gibt keine Analyse und
keine Werbung. WDR und ARD erhalten beim Streamen die IP-Adresse. Apple verlangt dafür nur dann eine Angabe, wenn der
Entwickler oder seine Partner sie länger als nötig speichern. Beim WDR am besten gleich mitfragen.

## EU-Händlerstatus

App Store Connect fragt danach. Für eine kostenlose App ohne Einnahmen kommt „This is not a trader account“ in Frage.
Das muss der Entwickler selbst einschätzen.

## Hinweise für die Prüfung

Die eigenen Kontaktdaten (Name, E-Mail, Telefon) nur in App Store Connect eintragen, nicht hier.

```text review
No sign-in is required. The app starts playing the live radio stream on launch.

What it does: Lauschbande plays "MausRadio", the children's radio live stream of the German public broadcaster WDR. Original animated characters, drawn entirely in code, react to the audio in real time.

Rights: The written permission from WDR to use the live stream, the programme data and the name "MausRadio" is attached.

How to test:
1. Launch the app. Audio starts and the characters move to the sound.
2. Press Play/Pause to stop. The characters fall asleep.
3. "Programm" shows the schedule. The gear opens the settings: child's name (stored only on the device) and scene.
4. After two minutes without input, a full-screen dance scene starts. OK, Back or any arrow key returns.
5. The info button shows version details and the privacy policy ("Datenschutz").

Kids Category: no ads, no purchases, no third-party analytics, no accounts and no links out of the app. Web addresses are shown as plain text only.

The idle timer is disabled only while audio is playing, and is enabled again after three hours of the dance scene.
```
