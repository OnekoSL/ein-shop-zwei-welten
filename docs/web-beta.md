# Ein Shop, zwei Welten im Browser

Die Web-Beta 0.14.0 bietet die deutschsprachige Kampagne der Windows-Fassung mit vier Schwierigkeitsgraden, drei Speicherplätzen und einer freiwilligen Wochenaufgabe. Sie ist für Computer und Tablets im Querformat ausgelegt. Auch angemeldete Besucher spielen lokal. Spielstände und Ergebnisse bleiben auf dem Gerät. Es gibt keine Onlinewertung.

Die Website-Einbindung liegt als Vorschau vor. Das Buildskript veröffentlicht nichts auf onekoswork.com.

[![Die Fantasywelt am Markttag in der Web-Beta](bilder/30-web-beta.png)](bilder/30-web-beta.png)

## Entpacktes Webpaket ausprobieren

1. Das Web-ZIP vollständig entpacken und im entpackten Ordner ein Terminal öffnen. Für die Vorschau genügt eine aktuelle Node.js-Installation.
2. Mit `node vorschau.mjs` den lokalen Server starten und die [deutsche Karte](http://127.0.0.1:8080/de.html#spiele) oder die [englische Karte](http://127.0.0.1:8080/en.html#games) öffnen. Erst der Klick auf **Im Browser spielen** lädt die Spieldaten. Ein Doppelklick auf die HTML-Datei reicht nicht.
3. Nach dem Spielen das Browserfenster schließen und den Server mit Strg+C beenden. Ist Port 8080 belegt, geht auch `node vorschau.mjs 8081`. Für vorhandene Spielstände wieder dieselbe Adresse und denselben Port verwenden.

Die Datei `VORSCHAU.txt` im Archiv beschreibt den Start. Für die optionale Windows-Schaltfläche das separate Windows-ZIP derselben Version neben `vorschau.mjs` ablegen. Die Vorschau bindet nur an `127.0.0.1` auf dem eigenen Rechner. Zum Test auf einem separaten Tablet ist eine geeignete HTTPS-Vorschauseite erforderlich.

## Lokal erstellen

Unter Windows werden PowerShell 7, Godot 4.7.2 Standard und Node.js benötigt. Der lokale Test lief mit Node.js 25.7.0. Build und Testserver benötigen keine npm-Pakete. Für die automatisierten Browsertests kommt Playwright hinzu. Alle Befehle beginnen im Projektverzeichnis.

Wenn Engine oder Vorlagenarchiv fehlen, bereitet `pwsh -File tools/setup_godot.ps1` die Godot-Dateien vor. Das vorhandene Archiv `.tools/downloads/Godot_v4.7.2-stable_export_templates.tpz` genügt. Die Webvorlagen müssen nicht im Benutzerprofil installiert sein.

```powershell
pwsh -File tools/build_web.ps1
node tools/serve_web.mjs 0.14.0 8080
```

Der Server lauscht nur auf dem lokalen Rechner. Mit Strg+C lässt er sich beenden. Ohne Versionsargument liest er die Version aus `game/project.godot`. Nach einem erneuten Build den Testserver neu starten.

- [Deutsche Kartenvorschau](http://127.0.0.1:8080/de.html#spiele)
- [Englische Kartenvorschau](http://127.0.0.1:8080/en.html#games)
- [Direkt zum Spiel](http://127.0.0.1:8080/spiele/ein-shop-zwei-welten/)

Für den Test des Windows-Downloads muss auch das [Windows-Paket](entwicklung.md#windows-build-erstellen) derselben Version unter `build/windows/` liegen. Das Webskript baut keine Windows-EXE.

### Ablauf und Ergebnis

1. Das Skript prüft die Engineversion und die SHA-512-Prüfsumme des Vorlagenarchivs. Es entnimmt daraus `web_nothreads_debug.zip` und `web_nothreads_release.zip`.
2. Es kopiert die Spielquellen in einen temporären Unterordner von `build/web/`. Nur dort ersetzt [das Web-Preset](../web/export_presets.cfg) die Windows-Konfiguration. Der Webexport nutzt den Compatibility-Renderer, keine Threads und alle Ressourcen. Mehrere Bilder werden erst zur Laufzeit anhand ihrer Dateinamen geladen.
3. Die PNG-Importe der Kopie werden auf verlustbehaftete Kompression mit Qualität 0,85 umgestellt. Die Importgröße der Städte, der Werkstatt, der Märkte und der Festillustrationen wird im Browser-Build auf maximal 1.200 Pixel je Kante begrenzt. Porträtbögen behalten ihre volle Auflösung. Zwei kleine JPEG-Vorschauen entstehen aus den Stadtbildern. Bilder und Importe im Quellprojekt bleiben unberührt.
4. Nach Import und Export verpackt [das Node-Skript](../tools/package_web.mjs) das Spiel mit [HTML](../web/shell.html), [CSS](../web/shell.css) und [JavaScript](../web/shell.js). Es erzeugt gzip-Dateien auf Stufe 6 und Brotli-Dateien auf Stufe 5. Die Lizenzen der Godot Engine und der verwendeten Bibliotheken sowie die vorhandene Schriftlizenz liegen auf der Spielseite unter „Lizenzen“.

Für 0.14.0 entstehen `build/web/EinShopZweiWelten-0.14.0/`, das Archiv `build/web/EinShopZweiWelten-0.14.0-web.zip` und dessen SHA-256-Datei. Der Versionsordner enthält `build.json` mit Dateipräfix, Zielname des Windows-Downloads und Größen in Byte. Die Größen beziehen sich auf das Spiel einschließlich Hülle und Vorschauen. Sie schließen Website-Karten, lokalen Testserver, Lizenzseiten, HTTP-Kopfzeilen und das separate Windows-Archiv aus. Der tatsächliche Transfer hängt von Browser und Server ab. Die Protokolle stehen unter `build/web/logs/`.

Für das lokale Paket 0.14.0 ergeben sich 53.509.459 Byte unkomprimiert, 23.923.206 Byte mit gzip und 22.032.929 Byte mit Brotli. Das Brotli-Paket ist gegenüber 0.13.0 mit 23.630.257 Byte um knapp 6,8 % kleiner. Beim Webexport werden nur die Kopien der großen Szenenbilder verkleinert. Die Originalbilder und die Windows-Fassung behalten ihre Auflösung.

Mit `-GameDir` kann das Buildskript eine andere vollständige Kopie des Spielverzeichnisses exportieren. Dabei bleibt die Webhülle aus diesem Projekt aktiv. Ältere GDScript-Versionen ohne die Web-Schnittstelle bieten weder Dateiübertragung noch eine Warnung für laufende Tage.

## Bedienung und Speicherstand

Die Spielseite zeigt schon vor dem Start der Engine die Ladeanzeige. Sobald die Tabsperre erteilt ist, fordert der Browser die beiden großen Dateien parallel zum Startskript an. Die Anzeige unterscheidet Vorbereitung, Download und Öffnen der Werkstätten. Bei einem Fehler gibt es einen erneuten Versuch und einen Link zum Windows-Download.

Auf dem Tablet zuerst ins Querformat drehen und, sofern angeboten, **Vollbild** wählen. Das Spielfeld bleibt im Format 16:9. Die Seite vergrößert die äußeren Schaltflächen für Touchbedienung und berücksichtigt Displayaussparungen. Ein Hinweis im Hochformat lässt das Spiel zugänglich. Die Webfassung aktiviert auf Touchgeräten Godots experimentelle Bildschirmtastatur. Kleine Telefone sind kein geprüftes Ziel.

### Drei Speicherplätze

Im Hauptmenü zuerst den Platz wählen. Die hervorgehobene Karte zeigt Schwierigkeit und Tage in der Reihenfolge **Unsere Welt / Fantasywelt**. Fortsetzen, Neues Spiel, Sicherung laden, Import und Export gelten nur für diesen Platz. Beim erneuten Start ist der zuletzt erfolgreich gespeicherte Platz ausgewählt. Ein bloßer Wechsel der Auswahl schreibt keine Daten.

| Platz | Spielstand | Sicherung |
| --- | --- | --- |
| 1 | `savegame.json` | `savegame.json.bak` |
| 2 | `savegame-2.json` | `savegame-2.json.bak` |
| 3 | `savegame-3.json` | `savegame-3.json.bak` |

Der bisherige Spielstand und seine Sicherung liegen ohne Umbenennen auf Platz 1. Ältere Formate werden beim Laden im Speicher in Format 12 überführt. Die Datei ändert sich erst beim Speichern. **Sicherung laden** erfordert Bestätigung. Bei zwei gültigen Ständen werden die Rollen getauscht. Ist die Hauptdatei beschädigt, bleibt die gültige Sicherung erhalten. `last-slot.txt` merkt sich den zuletzt gespeicherten Platz. Im Zweifel startet die Auswahl auf Platz 1.

Der Browser legt den Stand mit der normalen Godot-Speicherung in IndexedDB ab. Das [Startskript](../web/shell.js) übergibt `--save-dir=user://ein-shop-zwei-welten` unterhalb der normalen Godot-Ablage. Derselbe Browser, dasselbe Profil sowie gleiches Protokoll, gleicher Host und gleicher Port sind für das Wiederfinden wichtig. Bereits ein Wechsel von `127.0.0.1` zu `localhost` kann zu einer anderen Ablage führen.

Ein begonnener Tag ist erst nach dem Abschluss gespeichert. „Zur Spieleübersicht“ fragt bei einem offenen Tag nach. Beim Schließen oder Neuladen kann der Browser eine eigene Warnung zeigen. Der Browser entscheidet, ob er sie zulässt. Nach erfolgreichem Schreiben stößt das Spiel die Synchronisierung an. Die Seite wartet beim Rückweg kurz, bis die Anzeige „Spielstand wird lokal gesichert …“ verschwindet. Diese kurze Wartezeit garantiert keinen abgeschlossenen Schreibvorgang bei einem Browserabsturz.

Bei blockiertem Speicher warnt die Seite. Privatfenster, das Löschen der Websitedaten oder eine Speicherbereinigung können auch bereits gespeicherte Partien entfernen. Vor dem Schließen im Hauptmenü **Exportieren** wählen, um eine eigene JSON-Kopie zu behalten. Über **Spielstand importieren** kann dieselbe Datei in Windows oder im Browser wieder eingelesen werden. Die Auswahl ist auf 8 MiB begrenzt. Das Spiel prüft die Daten vor der Übernahme und fragt vor dem Ersetzen nach. Der Dateiinhalt bleibt lokal.

Die Web Locks API lässt pro Browserprofil und Website nur einen aktiven Spieltab zu. Die Sperre gilt für alle drei Plätze über Versions- und Sprachwechsel hinweg. Bei schnellem Neuladen prüft die Seite nach 750 ms erneut, ob der vorige Tab die Sperre freigegeben hat. Ein zweiter Tab zeigt einen Hinweis, bevor er die Engine oder das Paket lädt. Nach dem Schließen des ersten Tabs „Erneut versuchen“ wählen. Fehlt die Sperrfunktion, startet das Spiel vorsichtshalber nicht.

### Freiwillige Wochenaufgabe

Über **Wochenaufgabe** am unteren Rand lässt sich das aktuelle Ziel jederzeit lesen. Im Hauptmenü einen freien Platz wählen, die Wochenaufgabe öffnen und den Start bestätigen. Bei einem belegten Platz erscheint eine Warnung. Die Aufgabe erzeugt eine normale Kampagne mit Omas Brief und einem gemeinsamen Startwert. Nach je sieben Tagen lassen sich die beiden Kassen getrennt vergleichen. Die Partie bleibt anschließend spielbar und kann wie jede andere als JSON übertragen werden.

Der Wochenwechsel erfolgt montags um 0 Uhr UTC nach der Uhr des Geräts. Der Startwert `event_seed` ergibt sich aus ISO-Wochenjahr × 100 plus Kalenderwoche. Vergleiche sind für dieselbe Spielversion und denselben Startwert sinnvoll. Entscheidungen bleiben frei. Das Spiel prüft die Einhaltung der Aufgabe nicht. Es gibt keinen Serverabgleich, keinen automatischen Neustart und keine Einträge in einer Rangliste.

## Einbindung bei Oneko’s Work

Das Paket bietet nur die Einbindung für das Spiel. Bestehende Navigation, Sprachauswahl, Kontofunktionen und Hinweise der Website bleiben beim Betreiber.

1. Den Inhalt von `spiele/ein-shop-zwei-welten/` unter dem gleichnamigen stabilen Webpfad bereitstellen. Zusätzlich die passende Datei `EinShopZweiWelten-0.14.0-windows-x64.zip` aus `build/windows/` in denselben Webordner legen. Die Website kann die Windows-Datei auch über eine entsprechende Serverregel ausliefern. `vorschau.mjs`, `VORSCHAU.txt` und `build.json` werden nur lokal benötigt.
2. Die einzelne Stylesheet-Verknüpfung aus `karten/head.html` in den Kopf der beiden Sprachseiten aufnehmen. Das Fragment `karten/de.html` im Spielebereich der deutschen Seite und `karten/en.html` im entsprechenden englischen Bereich einfügen. Diese Fragmente ersetzen keine vorhandene HTML-Seite. Die Vorschau im lokalen Testserver ist nur ein Rahmen um die Fragmente.
3. Die Karten laden höchstens Stylesheet und Vorschauen. Erst die Spielseite startet den großen Download. Die englische Karte nennt die deutsche Spielsprache und übergibt `?lang=en`. Die Rückwege führen zu `/de.html#spiele` bzw. `/en.html#games`. Vor dem Veröffentlichen beide Sprungziele auf der Website prüfen.
4. Die Spieleseite braucht HTTPS, WebGL 2, WebAssembly, Fetch und Web Locks. Die lokale Vorschau läuft über die Loopback-Adresse. Ein Öffnen der HTML-Datei per Doppelklick genügt nicht. Die Fassung ohne Threads setzt keine zusätzlichen COOP- oder COEP-Header für SharedArrayBuffer voraus.

| Dateien | Content-Type |
| --- | --- |
| `.wasm` | `application/wasm` |
| `.pck` | `application/octet-stream` |
| `.js`, einschließlich Audio-Worklets | `text/javascript` |
| `.html` und `.css` | `text/html` und `text/css` |
| `.jpg`, `.png`, `.zip` | `image/jpeg`, `image/png`, `application/zip` |

Der Webserver wählt passend zu `Accept-Encoding` die zusätzliche Datei `.br` oder `.gz` und setzt `Content-Encoding` auf `br` bzw. `gzip` sowie `Vary: Accept-Encoding`. Der MIME-Typ bleibt der der Originaldatei. Ohne passende Kompression liefert der Server die Originaldatei aus. Komprimierte Dateien nicht nochmals komprimieren.

Die Namen der Spieldateien enthalten Versionsnummer und Inhaltskennung. Zuerst die neuen Dateien und das Windows-Paket bereitstellen, dann die Spielseite und beide Karten samt CSS-Verweis ersetzen. Die versionsgebundenen Dateien dürfen lange im Cache liegen. Für `index.html` und die wechselnden Website-Fragmente eine erneute Prüfung oder `no-store` vorsehen. Alte Dateisätze während des Wechsels verfügbar lassen.

## Lokale Prüfung von 0.14.0

Am 20. Dezember 2026 bestanden die fertigen Spieldateien den lokalen Browsertest unter Windows mit Chrome 159, Edge 159, Firefox 162 und WebKit 27.2 in getrennten Browserprofilen. Firefox und WebKit stammen aus Playwright. Die Touchprüfung simuliert ein Tablet im Desktopbrowser. Die Prüfung auf echten Tablets und mit Safari auf Apple-Geräten steht aus.

| Test | Erwartetes Ergebnis |
| --- | --- |
| Neues Spiel, Omas Brief, Tab schließen und wieder öffnen | Alle Felder des gespeicherten Spielstands stimmen überein. |
| Zweiter Tab, beschädigte und übergroße Datei, abgebrochener Import | Der zweite Tab lädt keine Spielpakete. Die bestehende Partie bleibt unverändert. |
| Speicherplätze | Auf Platz 1 bleibt die erste Partie, auf Platz 2 beginnt „Unmöglich“, auf Platz 3 die Wochenaufgabe. Nach Import, Wiederherstellung und Neustart stimmen alle drei Stände mit den vorherigen Exporten überein. |
| Altes Format und Übertragung | Format 11 wird mit erhaltenen Kassen und Buchungen eingelesen. Nach dem Wechsel von Windows zum Browser und zurück stimmt der vollständige Stand aus Format 12 überein. |
| Zwei Welten | Nach 27 Besuchen folgt der Wochenmarkt in der Fantasywelt an Tag 14. Alle vier Browser liefern beim Abschluss dieselbe JSON-Datei wie die native Spiellogik. |
| Abrechnung | Beide Reihenfolgen an Tag 366 liefern jeweils alle Felder der Windows-Referenz und das gute Ende. |
| Abbruch und Speicherung | Die Rückkehr zur Spieleübersicht lässt sich während eines Besuchs abbrechen oder bestätigen. Ist IndexedDB gesperrt, erscheinen ein Hinweis und die Möglichkeit zum Dateiexport. |
| Tablet | In 768 × 1024 erscheint ein Drehhinweis. In 1024 × 768 verschwindet er. Platzwahl, Schwierigkeit und Export reagieren auf Touch. |

Das entpackte ZIP einer Entwicklungsversion wurde über `node vorschau.mjs` geprüft. Beide Sprachkarten waren erreichbar. In Chrome lud die deutsche Karte keine Spieldaten. Nach dem Start forderte der Browser WebAssembly und Spielpaket jeweils einmal an. Mit simulierter Uhr zeigte die Wochenaufgabe am 1. Januar 2027 noch den Startwert 202653 und am 4. Januar den Wert 202701.

Die ausgelieferten Daten von WebAssembly, Spielpaket und beiden Startskripten stimmten unkomprimiert sowie nach dem Entpacken von gzip und Brotli mit den Originaldateien überein. Die aktuellen Größen je Übertragungsart stehen in `build.json`. Das Archiv enthält alle drei Varianten und ist deshalb größer.

### Browsertest wiederholen

Zuerst den Web-Build erstellen und das [Spielprojekt importieren](entwicklung.md). Das [Werkstattbuchskript](../tools/qa_journal.gd) spielt die Begegnungen durch und erzeugt die Vergleichsstände. Der [Browsertest](../tools/qa_web.cjs) startet selbst einen lokalen Server und nutzt einen eigenen Browserkontext. Die Beispiele installieren nur die Testwerkzeuge in einem getrennten Ordner. Chrome und Edge müssen als lokale Browser verfügbar sein.

```powershell
$qa = Join-Path (Get-Location) 'build/qa/web-0140'
$godot = (Resolve-Path '.tools/godot-4.7.2/*console.exe').Path
$script = (Resolve-Path 'tools/qa_journal.gd').Path
& $godot --headless --path game --script $script -- "$qa/fixtures"
if ($LASTEXITCODE -ne 0) { throw 'Die Referenzpartien sind fehlgeschlagen.' }
$run = (Get-ChildItem "$qa/fixtures/run-*" -Directory | Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName
npm.cmd install --prefix $qa --ignore-scripts playwright@1.66.1
$env:NODE_PATH = "$qa/node_modules"
$env:PLAYWRIGHT_BROWSERS_PATH = "$qa/browsers"
& "$qa/node_modules/.bin/playwright.cmd" install firefox webkit
foreach ($browser in 'chrome','msedge','firefox','webkit') {
    node tools/qa_web.cjs "$qa/screens" "$run" $browser
    if ($LASTEXITCODE -ne 0) { throw "Fehler in $browser" }
}
```

Als viertes Argument akzeptiert das Skript einen älteren Spielstand, etwa aus 0.13.0. Ohne diese Datei erzeugt es eine Kopie der Referenzpartie mit Format 11. Für einen abweichenden Browserpfad lässt sich vor dem jeweiligen Einzelaufruf `SHOP_QA_BROWSER` setzen, für den Testport `SHOP_QA_PORT`. Die Prüfung umfasst alle Plätze, die Wochenaufgabe, die Wiederherstellung und in Chrome und Edge auch simulierte Touchbedienung. Die eigenständige Prüfung `tools/qa_slots.gd` verwendet denselben Aufruf wie `qa_journal.gd` mit einem eigenen Ausgabeordner.

## Abnahme auf einer Vorschauseite

- Chrome, Edge und Firefox testen, Safari separat prüfen. Übersicht und Spiel jeweils bei 960 × 540 und 1280 × 720 sowie im Vollbild öffnen. Fokus, Texteingabe, Tab, Escape und Scrollen prüfen.
- Auf einem Tablet ohne externe Tastatur die Ausrichtung wechseln, Preise ändern, längere Listen bewegen und JSON übertragen. Die Wochenaufgabe in einem freien Platz beginnen und danach die übrigen Plätze prüfen.
- Auf der Kartenseite dürfen keine `.wasm`- oder `.pck`-Anfragen erscheinen. Auf der Spielseite Ladeanzeige, Verbindungsabbruch und erneuten Start sowie die MIME-Typen und alle drei Übertragungsarten prüfen.
- Neue Partie, erster Verkauf, Weltwechsel, Tag 7 am Markt, Abschluss und erneuter Start im selben Browserprofil. Den letzten abgeschlossenen Tag samt Kassen und Lager vergleichen. Rückweg mit offenem Tag einmal abbrechen, einmal bestätigen.
- Zweiten Tab öffnen. Nur der erste darf spielen. Danach den ersten schließen und im zweiten erneut versuchen. Gesperrten Speicher sowie Privatfenster separat erproben.
- Spielstand aus 0.13.0 übernehmen, beschädigte und übergroße Datei ablehnen, Auswahl und Import abbrechen. Browserexport unter Windows öffnen und in Gegenrichtung testen. Beide Reihenfolgen der Abrechnung und die Ergebnisse bei identischen Entscheidungen vergleichen.

Der lokale Build und die Karten allein ersetzen diese Prüfungen auf dem vorgesehenen Webserver nicht.
