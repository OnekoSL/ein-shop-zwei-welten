# Ein Shop, zwei Welten im Browser

Die Web-Beta 0.18.0 bietet die deutschsprachige Kampagne der Windows-Fassung mit vier Schwierigkeitsgraden und drei Speicherplätzen. Sie lässt sich als Web-App installieren und nach der ersten Einrichtung offline spielen. Es gibt zwölf wechselnde Wochenaufgaben und eine freiwillige Bestenliste für dieses Gerät. Spielstände und Ergebnisse bleiben im Browserprofil. Das Spiel benötigt kein Konto.

Die [Testseite](http://127.0.0.1:8080/spiele/ein-shop-zwei-welten/test.html) zeigt die acht Höhepunkte im Jahreskalender und lässt dich das Leselicht für die Kinder ausprobieren. Das Buildskript veröffentlicht nichts auf onekoswork.com.

[![Die Fantasywelt am Markttag in der Web-Beta](bilder/30-web-beta.png)](bilder/30-web-beta.png)

## Entpacktes Webpaket ausprobieren

1. Das Web-ZIP vollständig entpacken und im entpackten Ordner ein Terminal öffnen. Für die Vorschau genügt eine aktuelle Node.js-Installation.
2. Mit `node vorschau.mjs` den lokalen Server starten und die [deutsche Karte](http://127.0.0.1:8080/de.html#spiele) oder die [englische Karte](http://127.0.0.1:8080/en.html#games) öffnen. Erst der Klick auf **Im Browser spielen** lädt die Spieldaten. Ein Doppelklick auf die HTML-Datei reicht nicht.
3. Nach dem Spielen das Browserfenster schließen und den Server mit Strg+C beenden. Ist Port 8080 belegt, geht auch `node vorschau.mjs 8081`. Für vorhandene Spielstände wieder dieselbe Adresse und denselben Port verwenden.

Die Datei `VORSCHAU.txt` im Archiv beschreibt den Start. Für die optionale Windows-Schaltfläche das separate Windows-ZIP derselben Version neben `vorschau.mjs` ablegen. Die Vorschau bindet nur an `127.0.0.1` auf dem eigenen Rechner. Zum Test auf einem separaten Tablet ist eine geeignete HTTPS-Vorschauseite erforderlich.

## App installieren und offline spielen

1. Bei bestehender Verbindung die Spielseite öffnen. Die erste Einrichtung beginnt nach dem Spielstart. Über **App & Offline** beziehungsweise **App** auf dem Smartphone lässt sich der Fortschritt prüfen.
2. Auf **Offline bereit** und den grünen Punkt warten. Wenn der Browser die Installation anbietet, **App installieren** wählen. Ansonsten im Browsermenü nach der Installationsfunktion oder im Teilen-Menü nach **Zum Home-Bildschirm** suchen.
3. Die installierte App oder ein Lesezeichen für die direkte Spieladresse öffnen. Die Spieleübersicht und der separate Windows-Download benötigen weiterhin eine Verbindung. Offline lässt sich die Partie auch direkt im selben Browserprofil spielen.

Für den lokalen Test ist die [direkte Spieladresse](http://127.0.0.1:8080/spiele/ein-shop-zwei-welten/) entscheidend. Beim ersten Start muss der Vorschau-Server laufen. Nach der Bereitschaft kann er für einen Offline-Test ausgeschaltet werden. Vor einem Update den Server wieder starten.

Das Spiel bewahrt seine Dateien und die Spielstände getrennt auf. Eine installierte App kann je nach Gerät eine eigene Ablage bekommen. Vor einem Wechsel wichtige Spielstände exportieren. Der Browser kann den Offline-Speicher bei Platzmangel bereinigen. Ist die Offline-Einrichtung blockiert, kann die Webfassung mit Verbindung weiterlaufen.

### Updates übernehmen

Unter **App & Offline** kannst du mit **Nach Updates suchen** die neue Version laden. Während des Downloads bleibt die bisherige Fassung spielbar. Erst wenn alle Dateien vorliegen, heißt die Schaltfläche **Update**. Schließe deinen Tag ab, kehre ins Hauptmenü zurück und wähle **Aktualisieren und neu starten**. Wenn gerade noch gespeichert wird, warte kurz. Bei gesperrtem Speicher zuerst einen Spielstand exportieren.

Du kannst das Update auch später übernehmen. Sobald alle Spielfenster geschlossen sind, übernimmt die nächste Sitzung den vollständigen Download. Beim Wechsel von 0.17.0 auf 0.18.0 funktionieren beide Wege. Bricht die Übertragung ab, kannst du die Suche erneut starten.

## Lokal erstellen

Unter Windows werden PowerShell 7, Godot 4.7.2 Standard und Node.js benötigt. Der lokale Test lief mit Node.js 25.7.0. Build und Testserver benötigen keine npm-Pakete. Für die automatisierten Browsertests kommt Playwright hinzu. Alle Befehle beginnen im Projektverzeichnis.

Wenn Engine oder Vorlagenarchiv fehlen, bereitet `pwsh -File tools/setup_godot.ps1` die Godot-Dateien vor. Das vorhandene Archiv `.tools/downloads/Godot_v4.7.2-stable_export_templates.tpz` genügt. Die Webvorlagen müssen nicht im Benutzerprofil installiert sein.

```powershell
pwsh -File tools/build_web.ps1
node tools/serve_web.mjs 0.18.0 8080
```

Der Server lauscht nur auf dem lokalen Rechner. Mit Strg+C lässt er sich beenden. Ohne Versionsargument liest er die Version aus `game/project.godot`. Nach einem erneuten Build den Testserver neu starten.

- [Deutsche Kartenvorschau](http://127.0.0.1:8080/de.html#spiele)
- [Englische Kartenvorschau](http://127.0.0.1:8080/en.html#games)
- [Testseite mit Spieleinstieg](http://127.0.0.1:8080/spiele/ein-shop-zwei-welten/test.html)
- [Direkt zum Spiel](http://127.0.0.1:8080/spiele/ein-shop-zwei-welten/)

Für den Test des Windows-Downloads muss auch das [Windows-Paket](entwicklung.md#windows-build-erstellen) derselben Version unter `build/windows/` liegen. Das Webskript baut keine Windows-EXE.

### Ablauf und Ergebnis

1. Das Skript prüft die Engineversion und die SHA-512-Prüfsumme des Vorlagenarchivs. Es entnimmt daraus `web_nothreads_debug.zip` und `web_nothreads_release.zip`.
2. Es kopiert die Spielquellen in einen temporären Unterordner von `build/web/`. Nur dort ersetzt [das Web-Preset](../web/export_presets.cfg) die Windows-Konfiguration. Der Webexport nutzt den Compatibility-Renderer, keine Threads und alle Ressourcen. Mehrere Bilder werden erst zur Laufzeit anhand ihrer Dateinamen geladen.
3. Die PNG-Importe der Kopie werden auf verlustbehaftete Kompression mit Qualität 0,85 umgestellt. Für Städte, Werkstatt, Werkbank, Zauber, Omas Geschichte, Märkte, Feste und Jahresereignisse gilt eine Obergrenze von 1.200 Pixeln je Kante. Einzelne Gästeporträts und der Trödler werden auf 720 Pixel begrenzt. Porträtbögen behalten ihre volle Auflösung. Zwei kleine JPEG-Vorschauen entstehen aus den Stadtbildern. Die Testseite erhält eine 1.080 Pixel breite JPEG-Version des Titelbilds und eine 900 Pixel breite Vorschau des Leseregals. [Das Exportskript](../web/export_icons.gd) rendert das Ladensymbol mit 192 und 512 Pixeln. Für den Kalender übernimmt es die Termine und Materialnamen direkt aus den Spieldaten und erzeugt acht 640 Pixel breite JPEG-Vorschauen. Bilder und Importe im Quellprojekt bleiben unberührt.
4. Nach Import und Export verpackt [das Node-Skript](../tools/package_web.mjs) das Spiel mit [HTML](../web/shell.html), [CSS](../web/shell.css) und [JavaScript](../web/shell.js). Es erzeugt gzip-Dateien auf Stufe 6 und Brotli-Dateien auf Stufe 5. Die Lizenzen der Godot Engine und der verwendeten Bibliotheken sowie die vorhandene Schriftlizenz liegen auf der Spielseite unter „Lizenzen“.

Für 0.18.0 entstehen `build/web/EinShopZweiWelten-0.18.0/`, das Archiv `build/web/EinShopZweiWelten-0.18.0-web.zip` und dessen SHA-256-Datei. Der Versionsordner enthält `build.json` mit Dateipräfix, Zielname des Windows-Downloads und Größen in Byte. Die Größen beziehen sich auf das Spiel einschließlich Hülle, App-Symbolen und Vorschauen. Sie schließen die Testseite mit Titelbild und Leseregal, Website-Karten, zweiten HTML-Einstieg für den Offline-Betrieb, lokalen Testserver, Lizenzseiten, HTTP-Kopfzeilen und das separate Windows-Archiv aus. Der tatsächliche Transfer hängt von Browser und Server ab. Die Protokolle stehen unter `build/web/logs/`.

Der lokale Export vom 21. Dezember 2026 mit der Kennung `spiel-0.18.0-d21f2fc95a33` enthält 62.174.158 Byte Spieldaten. Bei gzip sind es 32.551.566 Byte, bei Brotli 30.660.978 Byte. Die Zahlen beziehen sich auf die in `build.json` zusammengefassten Dateien. Darin enthalten sind 1.042.635 Byte für die acht Kalendervorschauen. Beim Einrichten der Offline-Funktion können weitere Übertragungen anfallen.

Der [Service Worker](../web/service-worker.js) verwendet eine vollständige Kopie der zugehörigen Version. Er speichert auch das [App-Manifest](../web/manifest.webmanifest), die Symbole und die Lizenzseiten. Die Spielstände in IndexedDB gehören nicht zu diesem Zwischenspeicher.

Mit `-GameDir` kann das Buildskript eine andere vollständige Kopie des Spielverzeichnisses exportieren. Dabei bleibt die Webhülle aus diesem Projekt aktiv. Ältere GDScript-Versionen ohne die Web-Schnittstelle bieten weder Dateiübertragung noch eine Warnung für laufende Tage.

## Bedienung und Speicherstand

Die Spielseite zeigt schon vor dem Start der Engine die Ladeanzeige. Sobald die Tabsperre erteilt ist, fordert der Browser die beiden großen Dateien parallel zum Startskript an. Die Anzeige unterscheidet Vorbereitung, Download und Öffnen der Werkstätten. Während längerer Wartezeiten wechseln die Spieltipps. Bei einem Fehler gibt es einen erneuten Versuch und einen Link zum Windows-Download.

Auf Tablets und größeren Smartphones zuerst ins Querformat drehen und, sofern angeboten, **Vollbild** wählen. Das Spielfeld bleibt im Format 16:9. Auf niedrigen Touchdisplays wandern die Bedienelemente an den rechten Rand, damit die ganze Höhe für das Spiel bleibt. Ein Hinweis im Hochformat lässt das Spiel zugänglich. Die Webfassung aktiviert auf Touchgeräten Godots experimentelle Bildschirmtastatur.

- **Lupe** antippen und anschließend den gewünschten Ausschnitt wählen. Die Ansicht startet bei 175 %, auf einem Spielfeld unter 500 Pixeln Breite bei 250 %. Mit **+** und **−** sind fünf Stufen zwischen 150 % und 300 % möglich. Verschiebe den goldenen Rahmen in der kleinen Übersicht per Finger, Maus oder Pfeiltasten. Die große Ansicht bleibt für Eingaben an der Werkbank frei. **Gesamt** zeigt wieder das vollständige Bild.
- **Zurück** beendet zuerst die Vergrößerung. Im Spiel entspricht die Taste Escape, etwa um ein Buch zu schließen oder zum Hauptmenü zurückzukehren.
- **Übersicht** führt zurück zur Website. Ein angefangener Tag erfordert eine Bestätigung. Bei fehlender Verbindung öffnet sich die Offline-Information.

### Verzauberung und Bewegung

Lerne **Verzauberung** in der Fantasybibliothek. Gehe danach in einen der Läden und öffne **Werkbank → Verzaubern**. In unserer Welt warten Lotta und die Kinder auf dich, in der Fantasywelt Aelira und Lumi. Vergleiche die beiden Möglichkeiten und schau dir an, wie der Zauber das Werkstück verändert. Bis zur Bestätigung kannst du die Vorschau kostenlos verlassen. Der Auftrag zählt nach dem Tagesabschluss. Beim nächsten Ladenbesuch erfährst du, was aus dem Stück geworden ist.

[![Lumis Truhe in der Web-Beta mit großen Schaltflächen für Touch](bilder/52-lumis-truhe-web.png)](bilder/52-lumis-truhe-web.png)

Unter **App & Offline → Zaubereffekte** hast du drei Möglichkeiten. **Automatisch** zeigt ruhiges Licht, wenn dein System weniger Bewegung anfordert oder der Browser höchstens vier logische Prozessoren oder 4 GB Arbeitsspeicher meldet. **Ruhig** zeigt den Zauber immer als Standbild. **Animiert** spielt die Bewegung auch auf schwächeren Geräten ab. Alle drei Varianten behalten die Beschreibung der Wirkung bei.

Tippe die gewünschte Einstellung an oder nutze Tab und die Pfeiltasten. Die Testseite und das Spiel merken sich die Auswahl im selben Browserprofil unter derselben Webadresse in `localStorage`. Bei gesperrtem Speicher gilt sie nur für die geöffnete Seite. Deine Auswahl verändert weder den Spielstand noch die Wertung.

### Jahreskalender

Über **Jahreskalender** am unteren Rand oder **Jahr** in der Seitenleiste siehst du die acht besonderen Wochen. Im Hauptmenü gelten die Tagesstände des gewählten Platzes, während der Partie die aktuellen Tage. Der Kalender öffnet sich bei einer laufenden Woche oder beim nächsten Termin einer der beiden Welten. Über **Frühling** bis **Winter** kannst du beide Städte vergleichen. Die Vorschau funktioniert auch offline.

Jede Stadt zählt ihre Tage getrennt. Wähle im Spiel bei einem Besuch **Stadtgeschehen** und entscheide dich spätestens am vorletzten Tag der Woche für ein Projekt. Komm an einem späteren Tag derselben Woche wieder. Du kannst persönlich helfen oder eine Einheit des angezeigten Materials spenden. Die Chronik im Spiel hält deine Entscheidungen fest.

Für Projekte in unserer Welt kommen Hinweise zu Omas Geschichte ins Werkstattbuch. Wenn du eine Woche verpasst hast, kannst du die fehlenden Seiten bei einem späteren Besuch über die **Rathausmappe** nachholen. Dafür bleibt Zeit bis zur Abrechnung in unserer Welt.

Die [Webansicht](../web/year.js) liest nur die beiden Tagesnummern. Sie ändert keine Spielstände und übermittelt keine Daten der Partie. Bei einem leeren Platz und auf der Testseite zeigt sie die Termine ohne Countdown.

### Drei Speicherplätze

Im Hauptmenü zuerst den Platz wählen. Die hervorgehobene Karte zeigt Schwierigkeit und Tage in der Reihenfolge **Unsere Welt / Fantasywelt**. Fortsetzen, Neues Spiel, Sicherung laden, Import und Export gelten nur für diesen Platz. Beim erneuten Start ist der zuletzt erfolgreich gespeicherte Platz ausgewählt. Ein bloßer Wechsel der Auswahl schreibt keine Daten.

| Platz | Spielstand | Sicherung |
| --- | --- | --- |
| 1 | `savegame.json` | `savegame.json.bak` |
| 2 | `savegame-2.json` | `savegame-2.json.bak` |
| 3 | `savegame-3.json` | `savegame-3.json.bak` |

Der bisherige Spielstand und seine Sicherung liegen ohne Umbenennen auf Platz 1. Ältere Formate werden beim Laden im Speicher in Format 16 überführt. In einem Spielstand aus 0.17.0 kannst du Verzauberung neu lernen. Die Listen für die Zauberaufträge und die Geschichte um das Farnblatt sind anfangs leer. Der bisherige Fortschritt bleibt erhalten. Die Datei ändert sich erst beim Speichern. **Sicherung laden** erfordert Bestätigung. Bei zwei gültigen Ständen werden die Rollen getauscht. Ist die Hauptdatei beschädigt, bleibt die gültige Sicherung erhalten. `last-slot.txt` merkt sich den zuletzt gespeicherten Platz. Im Zweifel startet die Auswahl auf Platz 1.

Der Browser legt den Stand mit der normalen Godot-Speicherung in IndexedDB ab. Das [Startskript](../web/shell.js) übergibt `--save-dir=user://ein-shop-zwei-welten` unterhalb der normalen Godot-Ablage. Derselbe Browser, dasselbe Profil sowie gleiches Protokoll, gleicher Host und gleicher Port sind für das Wiederfinden wichtig. Bereits ein Wechsel von `127.0.0.1` zu `localhost` kann zu einer anderen Ablage führen.

Ein begonnener Tag ist erst nach dem Abschluss gespeichert. „Zur Spieleübersicht“ fragt bei einem offenen Tag nach. Beim Schließen oder Neuladen kann der Browser eine eigene Warnung zeigen. Der Browser entscheidet, ob er sie zulässt. Nach erfolgreichem Schreiben stößt das Spiel die Synchronisierung an. Die Seite wartet beim Rückweg kurz, bis die Anzeige „Spielstand wird lokal gesichert …“ verschwindet. Diese kurze Wartezeit garantiert keinen abgeschlossenen Schreibvorgang bei einem Browserabsturz.

Bei blockiertem Speicher warnt die Seite. Privatfenster, das Löschen der Websitedaten oder eine Speicherbereinigung können auch bereits gespeicherte Partien entfernen. Vor dem Schließen im Hauptmenü **Exportieren** wählen, um eine eigene JSON-Kopie zu behalten. Über **Spielstand importieren** kann dieselbe Datei in Windows oder im Browser wieder eingelesen werden. Die Auswahl ist auf 8 MiB begrenzt. Das Spiel prüft die Daten vor der Übernahme und fragt vor dem Ersetzen nach. Der Dateiinhalt bleibt lokal.

Die Web Locks API lässt pro Browserprofil und Website nur einen aktiven Spieltab zu. Die Sperre gilt für alle drei Plätze über Versions- und Sprachwechsel hinweg. Bei schnellem Neuladen prüft die Seite nach 750 ms erneut, ob der vorige Tab die Sperre freigegeben hat. Ein zweiter Tab zeigt einen Hinweis, bevor er die Engine oder das Paket lädt. Nach dem Schließen des ersten Tabs „Erneut versuchen“ wählen. Fehlt die Sperrfunktion, startet das Spiel vorsichtshalber nicht.

### Freiwillige Wochenaufgabe

Über **Wochenaufgabe** am unteren Rand oder **Woche** in der Seitenleiste lässt sich das aktuelle Ziel jederzeit lesen. Im Hauptmenü einen freien Platz wählen, die Wochenaufgabe öffnen und den Start bestätigen. Bei einem belegten Platz erscheint eine Warnung. Die Aufgabe erzeugt eine normale Kampagne mit Omas Brief und einem gemeinsamen Startwert. Nach je sieben Tagen lassen sich die beiden Kassen getrennt vergleichen. Die Partie bleibt anschließend spielbar und kann wie jede andere als JSON übertragen werden.

Der Wochenwechsel erfolgt montags um 0 Uhr UTC nach der Uhr des Geräts. Der Startwert `event_seed` ergibt sich aus ISO-Wochenjahr × 100 plus Kalenderwoche. Über den Jahreswechsel läuft die [Abfolge der zwölf Ziele](../web/weekly.js) weiter. Je Welt zählt zum Beispiel ein Marktbesuch am siebten Tag, ein Rezeptkauf oder der Verkauf von Möbeln mit fremden Rohstoffen. Die genaue Bedingung steht im Wochenfenster.

Vier Aufgaben greifen die Werkbank auf. Wie alle Wochenaufgaben sind sie ohne einen bestimmten Zufallsfund möglich.

| Woche | Ziel |
| --- | --- |
| Trödelrunde | Lerne Reparatur in der Fantasybibliothek und besuche in beiden Welten den Wochenmarkt. |
| Ein zweites Leben | Restauriere ein Stück und verkaufe in jeder Welt mindestens ein Möbelstück. |
| Doppelauftrag | Restauriere zwei Stücke. Zwei Aufträge aus derselben Welt zählen ebenfalls. |
| Ein Licht für beide Läden | Erledige in jeder Welt einen persönlichen Zauberauftrag. Zwei Aufträge in nur einem Laden reichen hier nicht aus. |

Für **Ein Licht für beide Läden** kannst du den ersten Tag in der Fantasybibliothek verbringen und die Verzauberung lernen. Hilf danach zum Beispiel Aelira bei ihrer Nachtwache und Lotta mit Oskars Schreibtisch. Eine frühere Reparatur der Möbel ist dafür keine Voraussetzung.

Nur fertige Restaurierungen aus einem abgeschlossenen Tag zählen. Eine Untersuchung genügt noch nicht. In unserer Welt kannst du Oskars Schreibtisch mit Buchenholz und Tareks Stuhl mit Leinen restaurieren.

### Lokale Bestenliste

Am Beginn von Tag 8 in **beiden** Welten ins Hauptmenü zurückkehren. Dort den Platz der Wochenpartie wählen und **Wochenaufgabe → Lokale Bestenliste** öffnen. Die Prüfung berücksichtigt eine Partie auf Normal mit dem aktuellen Startwert und einem vollständigen Geschäftsbuch über 14 Tagesabschlüsse. Bei Möbelverkäufen zählen die verkauften Stücke in der Auslage und am Marktstand. Auftragszahlungen zählen für diese Ziele nicht als Verkauf.

Bei erreichtem Ziel kann man **Ergebnis merken** wählen. Erst dann speichert die Seite Platznummer und beide Kassenstände mit Spielversion und Wochenkennung in `localStorage`. Es gibt getrennte Rangfolgen für Euro und Silbergroschen. Die besten zehn Einträge je Währung bleiben erhalten. Identische Beträge auf demselben Platz werden nur einmal aufgenommen. **Liste löschen** entfernt die lokale Wertung nach Bestätigung und lässt alle Spielstände unangetastet.

Die Liste zeigt nur die aktuelle Woche und Spielversion. Der erste neue Eintrag ersetzt die Liste der vorigen Woche oder Ausgabe. Ohne Eintrag bleiben die Spieldaten ebenfalls nutzbar. Es gibt keine Übermittlung der Ergebnisse und keine Prüfung durch einen Server. Die Uhr und importierte Dateien können den lokalen Vergleich beeinflussen.

## Testseite für Oneko’s Work

Die [deutsche Testseite](../web/test.html) liegt als eigene HTML-Seite unter `/spiele/ein-shop-zwei-welten/test.html` im Paket. Sie benötigt keinen Servercode. Beim Laden zeigt der Jahreskalender zunächst nur die beiden Frühlingsbilder. Die übrigen Bilder folgen beim Blättern. Erst **Im Browser spielen** öffnet die stabile Spieladresse mit dem Zusatz `?start=test` und lädt das Spielpaket. Der Rückweg führt zur Testseite. Da die Adresse bis auf den Zusatz gleich bleibt, kann man auf derselben Website dieselben Spielstände verwenden.

Unter **Ein Licht zum Lesen** kannst du zwischen dem unverzauberten Regal, dem einzelnen Buch und der ganzen Leseecke wechseln. Die Seite zeigt das Licht direkt im Bild, ohne die Spiel-Engine zu laden. Die Auswahl des Zaubers gilt nur für die Vorschau.

Mit **Rückmeldung vorbereiten** können Tester einen Text mit Versionsnummer in die Zwischenablage kopieren und selbst weitergeben. Bei gesperrter Zwischenablage lässt sich der Text manuell kopieren. Die Seite verschickt und speichert keine Berichte. Wer die Testseite per Link teilt, kann `#feedback` an die Adresse anhängen und so direkt die Rückmeldung öffnen.

## Einbindung bei Oneko’s Work

Das Paket bietet nur die Einbindung für das Spiel. Bestehende Navigation, Sprachauswahl, Kontofunktionen und Hinweise der Website bleiben beim Betreiber.

1. Den Inhalt von `spiele/ein-shop-zwei-welten/` unter dem gleichnamigen stabilen Webpfad bereitstellen. Zusätzlich die passende Datei `EinShopZweiWelten-0.18.0-windows-x64.zip` aus `build/windows/` in denselben Webordner legen. Die Website kann die Windows-Datei auch über eine entsprechende Serverregel ausliefern. `vorschau.mjs`, `VORSCHAU.txt` und `build.json` werden nur lokal benötigt.
2. Die einzelne Stylesheet-Verknüpfung aus `karten/head.html` in den Kopf der beiden Sprachseiten aufnehmen. Das Fragment `karten/de.html` im Spielebereich der deutschen Seite und `karten/en.html` im entsprechenden englischen Bereich einfügen. Diese Fragmente ersetzen keine vorhandene HTML-Seite. Die Vorschau im lokalen Testserver ist nur ein Rahmen um die Fragmente.
3. Die Karten laden höchstens Stylesheet und Vorschauen. Erst die Spielseite startet den großen Download. Die englische Karte nennt die deutsche Spielsprache und übergibt `?lang=en`. Die Rückwege führen zu `/de.html#spiele` bzw. `/en.html#games`. Vor dem Veröffentlichen beide Sprungziele auf der Website prüfen.
4. Die Spieleseite braucht HTTPS, WebGL 2, WebAssembly, Fetch und Web Locks. Die lokale Vorschau läuft über die Loopback-Adresse. Ein Öffnen der HTML-Datei per Doppelklick genügt nicht. Die Fassung ohne Threads setzt keine zusätzlichen COOP- oder COEP-Header für SharedArrayBuffer voraus.

| Dateien | Content-Type |
| --- | --- |
| `.wasm` | `application/wasm` |
| `.webmanifest` | `application/manifest+json` |
| `.pck` | `application/octet-stream` |
| `.js`, einschließlich Audio-Worklets | `text/javascript` |
| `.html` und `.css` | `text/html` und `text/css` |
| `.jpg`, `.png`, `.zip` | `image/jpeg`, `image/png`, `application/zip` |

Der Webserver wählt passend zu `Accept-Encoding` die zusätzliche Datei `.br` oder `.gz` und setzt `Content-Encoding` auf `br` bzw. `gzip` sowie `Vary: Accept-Encoding`. Der MIME-Typ bleibt der der Originaldatei. Ohne passende Kompression liefert der Server die Originaldatei aus. Komprimierte Dateien nicht nochmals komprimieren.

Die Namen der Spieldateien enthalten Versionsnummer und Inhaltskennung. Zuerst die neuen Dateien und das Windows-Paket bereitstellen, dann die Spielseite und beide Karten samt CSS-Verweis ersetzen. Die versionsgebundenen Dateien dürfen lange im Cache liegen. Für `index.html`, `test.html`, `service-worker.js` und die wechselnden Website-Fragmente eine erneute Prüfung oder `no-store` vorsehen. Der Service Worker muss direkt im Spielordner liegen, damit sein Geltungsbereich auf das Spiel beschränkt bleibt.

Die Offline-Kopie wird beim nächsten Online-Aufruf aktualisiert. Der Browser aktiviert die neue Version, sobald ihr vollständiger Dateisatz vorhanden und alle alten Spielfenster geschlossen sind oder der Spieler im Hauptmenü ausdrücklich neu startet. Alte Dateisätze während des Wechsels verfügbar lassen. Ein unterbrochener Download darf die bisherige Offline-Kopie nicht ersetzen.

## Lokale Prüfung von 0.18.0

Am 21. Dezember 2026 wurden Chrome 159, Edge 159 aus dem lokalen EdgeCore-Ordner, Firefox 162 und WebKit 27.2 unter Windows geprüft. Chrome und Edge testeten auch den Offline-Neustart, die automatische Wertung von Stuhlwoche und Doppelauftrag sowie Oskars Reparatur an der vergrößerten Werkbank. Beim Doppelauftrag floss die zweite Arbeit erst nach der Reparatur in die Wertung ein.

Für die Übernahme aus 0.17.0 diente die Weihnachtspartie mit drei Seiten der Rathausmappe, Tag 330 in unserer Welt und Tag 45 in der Fantasywelt. Der Test vergleicht alle alten Felder nach der Übernahme in Format 16 und prüft die Ausgangswerte für Verzauberung, Aufträge und Farnblatt.

Der Touchtest für **Ein Licht für beide Läden** spielt 14 Tage mit Startwert 202723. In der Fantasywelt lernt die Tischlerin die Verzauberung und hilft Aelira und Lumi. Aelira kommt an Tag 3 wieder, Lumi an Tag 4. Am siebten Tag unserer Welt verlässt die Tischlerin die Vorschau des Leselichts ohne Zusage. In der Wertung fehlt daraufhin unsere Welt. Der Test lädt den exportierten Stand vom Morgen erneut und schließt Lottas Auftrag ab. Erst dann ist der Eintrag möglich.

Der [Update-Test](../tools/qa_web_update.cjs) wechselte auf einem lokalen Prüfserver vom Paket 0.17.0 auf 0.18.0. Beim ersten Versuch brach die Übertragung des Spielpakets ab. Die bisherige Ausgabe blieb verfügbar. Ein zweiter Versuch holte die Dateien erneut vom Server. Das Update wartete bis zur Rückkehr ins Hauptmenü. Nach dem Neustart stimmten Spielstand, Kalender und der unabhängige Testcache. Der Test der Rückmeldung nutzte eine simulierte Zwischenablage.

Für das Leselicht meldeten drei simulierte Browserprofile vier oder acht logische Prozessoren und 4 oder 8 GB Arbeitsspeicher. Bei vier Prozessoren oder 4 GB zeigte die Automatik ruhiges Licht, bei acht Prozessoren und 8 GB eine Animation. Nach dem Umschalten des Systems auf reduzierte Bewegung blieben die Bilder in allen drei Profilen ruhig.

Die Prüfungen verwenden getrennte Browserprofile. Firefox und WebKit stammen aus Playwright. Tablet und Smartphone wurden mit Touch-Eingaben im Desktopbrowser simuliert. Echte Mobilgeräte, Safari und die Installation auf Betriebssystemebene bleiben offen. In einem Test der Vorgängerversion 0.15.0 war die Offline-Ablage bei sehr langem Profilpfad unter Windows blockiert. Ein kürzerer Pfad funktionierte.

| Test | Erwartetes Ergebnis |
| --- | --- |
| Neues Spiel, Omas Brief, Tab schließen und wieder öffnen | Alle Felder des gespeicherten Spielstands stimmen überein. |
| Zweiter Tab, beschädigte und übergroße Datei, abgebrochener Import | Der zweite Tab lädt keine Spielpakete. Die bestehende Partie bleibt unverändert. |
| Speicherplätze | Auf Platz 1 bleibt die erste Partie, auf Platz 2 beginnt „Unmöglich“, auf Platz 3 die Wochenaufgabe. Nach Import, Wiederherstellung und Neustart stimmen alle drei Stände mit den vorherigen Exporten überein. |
| Altes Format und Übertragung | Die Werte aus Format 15 bleiben vollständig erhalten. Nach dem Wechsel von Windows zum Browser und zurück stimmt der vollständige Stand aus Format 16 überein. |
| Jahreskalender | Acht Bilder und Termine, auch offline. Bei Tag 225 in unserer Welt und Tag 56 in der Fantasywelt öffnet sich der Herbst mit laufendem Hochwasser. Die Ansicht ändert den Spielstand nicht. |
| Zwei Welten | Nach 27 Besuchen folgt der Wochenmarkt in der Fantasywelt an Tag 14. Alle vier Browser liefern beim Abschluss dieselbe JSON-Datei wie die native Spiellogik. |
| Abrechnung | Beide Reihenfolgen an Tag 366 liefern jeweils alle Felder der Windows-Referenz und das gute Ende. |
| Abbruch und Speicherung | Die Rückkehr zur Spieleübersicht lässt sich während eines Besuchs abbrechen oder bestätigen. Ist IndexedDB gesperrt, erscheinen ein Hinweis und die Möglichkeit zum Dateiexport. |
| Tablet und Smartphone | In 768 × 1024 erscheint ein Drehhinweis. In 1024 × 768 verschwindet er. In 844 × 390 reagieren Lupe, Verschieben, Werkbank, Zurück und Export auf Touch. |
| Zaubereffekte | Die Vorschau folgt der Einstellung des Systems. Die manuelle Wahl über Touch und Pfeiltasten gilt auch nach dem Wechsel von der Testseite ins Spiel und beim Offline-Neustart. Zwei Aufnahmen der verzauberten Bank zeigen bei „Animiert“ verschiedene und bei „Ruhig“ identische Bilder. |
| Testseite und Update | In 375 × 667 laden weder WebAssembly noch Spielpaket. Ein Test der Rückmeldung kopiert nur die eingegebenen Angaben mit Versionsnummer in eine simulierte Zwischenablage. Ein unterbrochener Download lässt sich wiederholen. Die Aktualisierung im Hauptmenü erhält den Spielstand und fremde Zwischenspeicher. |
| Offline | Die App hat ein Manifest mit Symbolen beider Größen. Nach Schließen des Spieltabs und Sperren des Netzwerks lässt sich die Partie öffnen und unverändert exportieren. |
| Wochenaufgabe | Beim ISO-Jahreswechsel gilt der richtige Startwert. Ein vorbereiteter Spielstand mit 14 Buchungen erfüllt die Stuhlwoche. Aufnahme und Löschen der Wertung lassen alle Spielstände unverändert. Für den Doppelauftrag muss nach der Untersuchung auch die zweite Reparatur abgeschlossen sein. |

Für die manuelle Abnahme auch das entpackte ZIP über `node vorschau.mjs` starten. Beide Sprachkarten müssen ohne große Spieldateien laden. Erst der Start des Spiels löst die Anfragen nach WebAssembly und Spielpaket aus.

Im lokalen Build stimmten die Prüfsumme des Archivs und alle 90 Dateien im ZIP mit dem Versionsordner überein. Alle 22 gzip- und 22 Brotli-Dateien ergaben nach dem Entpacken bytegenau das jeweilige Original. Die Größen je Übertragungsart stehen in `build.json`. Das Archiv enthält alle drei Varianten und ist deshalb größer. Der lokale Server lieferte beide Sprachkarten und die erwarteten Dateitypen für WebAssembly, Spielpaket und die neuen Dateien der Bewegungseinstellung in allen drei Übertragungsarten.

### Browsertest wiederholen

Die Browser möglichst nacheinander prüfen. Bei einem parallelen Test aller vier Browser und der Aktualisierung meldete Chrome beim schnellen Offline-Neustart nach Shaderfehlern noch die Tabsperre. Beim Einzeltest öffnete sich die gespeicherte Partie offline wieder.

Zuerst den Web-Build erstellen und das [Spielprojekt importieren](entwicklung.md). Das [Werkstattbuchskript](../tools/qa_journal.gd) spielt die Begegnungen durch und erzeugt die Vergleichsstände. Der [Browsertest](../tools/qa_web.cjs) startet selbst einen lokalen Server und nutzt einen eigenen Browserkontext. Die Beispiele installieren nur die Testwerkzeuge in einem getrennten Ordner. Chrome und Edge müssen als lokale Browser verfügbar sein.

```powershell
$qa = Join-Path (Get-Location) 'build/qa/web-0180'
$godot = (Resolve-Path '.tools/godot-4.7.2/*console.exe').Path
$script = (Resolve-Path 'tools/qa_journal.gd').Path
& $godot --headless --path game --script $script -- "$qa/fixtures"
if ($LASTEXITCODE -ne 0) { throw 'Die Referenzpartien sind fehlgeschlagen.' }
$run = (Get-ChildItem "$qa/fixtures/run-*" -Directory | Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName
npm.cmd install --prefix $qa --ignore-scripts playwright@1.66.1
$env:NODE_PATH = "$qa/node_modules"
$env:PLAYWRIGHT_BROWSERS_PATH = "$qa/browsers"
& "$qa/node_modules/.bin/playwright.cmd" install firefox webkit
node tools/qa_web_update.cjs 'build/web/EinShopZweiWelten-0.18.0' "$qa/update"
if ($LASTEXITCODE -ne 0) { throw 'Fehler beim Test der Aktualisierung.' }
foreach ($browser in 'chrome','msedge','firefox','webkit') {
    node tools/qa_web.cjs "$qa/screens" "$run" $browser
    if ($LASTEXITCODE -ne 0) { throw "Fehler in $browser" }
}
```

Als drittes Argument für `qa_web_update.cjs` den Ordner `build/web/EinShopZweiWelten-0.17.0` angeben, um die Übernahme mit der vorherigen Version zu prüfen. Ohne diesen Ordner simuliert das Skript den Wechsel zwischen zwei Kennungen desselben Pakets.

Als viertes Argument akzeptiert `qa_web.cjs` einen Spielstand aus 0.17.0. Ohne diese Datei erzeugt es eine Kopie der Referenzpartie mit Format 15. Für einen abweichenden Browserpfad lässt sich vor dem jeweiligen Einzelaufruf `SHOP_QA_BROWSER` setzen, für den Testport `SHOP_QA_PORT`. Die Prüfung umfasst alle Plätze, den Jahreskalender, die Wochenaufgabe, die Wiederherstellung und in Chrome und Edge auch Offline-Neustart, Wertung und simulierte Touchbedienung. Die eigenständige Prüfung `tools/qa_slots.gd` verwendet denselben Aufruf wie `qa_journal.gd` mit einem eigenen Ausgabeordner.

## Abnahme auf einer Vorschauseite

- Chrome, Edge und Firefox testen, Safari separat prüfen. Übersicht und Spiel jeweils bei 960 × 540 und 1280 × 720 sowie im Vollbild öffnen. Fokus, Texteingabe, Tab, Escape und Scrollen prüfen.
- Auf einem Tablet ohne externe Tastatur die Ausrichtung wechseln, Preise ändern, längere Listen bewegen und JSON übertragen. Die Wochenaufgabe in einem freien Platz beginnen und danach die übrigen Plätze prüfen.
- Das Leselicht auf der Testseite mit der Systemeinstellung für reduzierte Bewegung ansehen. Zu **Animiert** wechseln und im Spiel prüfen, ob die Werkbank die Einstellung übernimmt. Bei schwächeren Geräten **Automatisch** und **Ruhig** vergleichen.
- Die App installieren und nach „Offline bereit“ alle Fenster schließen. Ohne Verbindung über das App-Symbol öffnen, einen Tag abschließen und neu starten. Beim nächsten Update die alte Fassung bis zum Ende des Downloads weiterspielen und anschließend alle Spielfenster schließen.
- Auf der Kartenseite dürfen keine `.wasm`- oder `.pck`-Anfragen erscheinen. Auf der Spielseite Ladeanzeige, Verbindungsabbruch und erneuten Start sowie die MIME-Typen und alle drei Übertragungsarten prüfen.
- Neue Partie, erster Verkauf, Weltwechsel, Tag 7 am Markt, Abschluss und erneuter Start im selben Browserprofil. Den letzten abgeschlossenen Tag samt Kassen und Lager vergleichen. Rückweg mit offenem Tag einmal abbrechen, einmal bestätigen.
- Zweiten Tab öffnen. Nur der erste darf spielen. Danach den ersten schließen und im zweiten erneut versuchen. Gesperrten Speicher sowie Privatfenster separat erproben.
- Spielstand aus 0.17.0 übernehmen, beschädigte und übergroße Datei ablehnen, Auswahl und Import abbrechen. Browserexport unter Windows öffnen und in Gegenrichtung testen. Beide Reihenfolgen der Abrechnung und die Ergebnisse bei identischen Entscheidungen vergleichen.

Der lokale Build und die Karten allein ersetzen diese Prüfungen auf dem vorgesehenen Webserver nicht.
