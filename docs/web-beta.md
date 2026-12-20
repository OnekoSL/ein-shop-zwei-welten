# Ein Shop, zwei Welten im Browser

Die Web-Beta ist für Desktop und Notebook gedacht. Sie enthält dieselbe deutschsprachige Kampagne wie die Windows-Fassung. Auch angemeldete Besucher spielen lokal ohne Wertung. Ein Konto ist nicht erforderlich. Das Paket enthält weder einen Upload für Spielstände noch eine Verbindung zur Bestenliste.

Die Website-Einbindung liegt als Vorschau vor. Das Buildskript veröffentlicht nichts auf onekoswork.com.

[![Die Fantasywelt am Markttag in der Web-Beta](bilder/30-web-beta.png)](bilder/30-web-beta.png)

## Lokal erstellen

Unter Windows werden PowerShell 7, Godot 4.7.2 Standard und Node.js benötigt. Der lokale Test lief mit Node.js 25.7.0. Build und Testserver benötigen keine npm-Pakete. Für die automatisierten Browsertests kommt Playwright hinzu. Alle Befehle beginnen im Projektverzeichnis.

Wenn Engine oder Vorlagenarchiv fehlen, bereitet `pwsh -File tools/setup_godot.ps1` die Godot-Dateien vor. Das vorhandene Archiv `.tools/downloads/Godot_v4.7.2-stable_export_templates.tpz` genügt. Die Webvorlagen müssen nicht im Benutzerprofil installiert sein.

```powershell
pwsh -File tools/build_web.ps1
node tools/serve_web.mjs 0.13.0 8080
```

Der Server lauscht nur auf dem lokalen Rechner. Mit Strg+C lässt er sich beenden. Ohne Versionsargument liest er die Version aus `game/project.godot`. Nach einem erneuten Build den Testserver neu starten.

- [Deutsche Kartenvorschau](http://127.0.0.1:8080/de.html#spiele)
- [Englische Kartenvorschau](http://127.0.0.1:8080/en.html#games)
- [Direkt zum Spiel](http://127.0.0.1:8080/spiele/ein-shop-zwei-welten/)

Für den Test des Windows-Downloads muss auch das [Windows-Paket](entwicklung.md#windows-build-erstellen) derselben Version unter `build/windows/` liegen. Das Webskript baut keine Windows-EXE.

### Ablauf und Ergebnis

1. Das Skript prüft die Engineversion und die SHA-512-Prüfsumme des Vorlagenarchivs. Es entnimmt daraus `web_nothreads_debug.zip` und `web_nothreads_release.zip`.
2. Es kopiert die Spielquellen in einen temporären Unterordner von `build/web/`. Nur dort ersetzt [das Web-Preset](../web/export_presets.cfg) die Windows-Konfiguration. Der Webexport nutzt den Compatibility-Renderer, keine Threads und alle Ressourcen. Mehrere Bilder werden erst zur Laufzeit anhand ihrer Dateinamen geladen.
3. Die PNG-Importe der Kopie werden auf verlustbehaftete Kompression mit Qualität 0,85 umgestellt. Zwei kleine JPEG-Vorschauen entstehen aus den Stadtbildern. Bilder und Importe im Quellprojekt bleiben unberührt.
4. Nach Import und Export verpackt [das Node-Skript](../tools/package_web.mjs) das Spiel mit [HTML](../web/shell.html), [CSS](../web/shell.css) und [JavaScript](../web/shell.js). Es erzeugt gzip-Dateien auf Stufe 6 und Brotli-Dateien auf Stufe 5. Die Lizenzen der Godot Engine und der verwendeten Bibliotheken sowie die vorhandene Schriftlizenz liegen auf der Spielseite unter „Lizenzen“.

Für 0.13.0 entstehen `build/web/EinShopZweiWelten-0.13.0/`, das Archiv `build/web/EinShopZweiWelten-0.13.0-web.zip` und dessen SHA-256-Datei. Der Versionsordner enthält `build.json` mit Dateipräfix, Zielname des Windows-Downloads und Größen in Byte. Die Größen beziehen sich auf das Spiel einschließlich Hülle und Vorschauen. Sie schließen Website-Karten, Lizenzseiten, HTTP-Kopfzeilen und das separate Windows-Archiv aus. Der tatsächliche Transfer hängt von Browser und Server ab. Die Protokolle stehen unter `build/web/logs/`.

Mit `-GameDir` kann das Buildskript eine andere vollständige Kopie des Spielverzeichnisses exportieren. Dabei bleibt die Webhülle aus diesem Projekt aktiv. Ältere GDScript-Versionen ohne die Web-Schnittstelle bieten weder Dateiübertragung noch eine Warnung für laufende Tage.

## Bedienung und Speicherstand

Die Spielseite zeigt beim Start den Fortschritt und bei einem Fehler einen erneuten Versuch sowie den Windows-Download. „Vollbild“ vergrößert die ganze Seite. Die Spieloberfläche behält das Format 16:9. Für schmale oder niedrige Fenster empfiehlt sich der Vollbildmodus. Kleine Touchdisplays sind noch kein geprüftes Ziel.

Der Browser legt den Stand mit der normalen Godot-Speicherung in IndexedDB ab. Das [Startskript](../web/shell.js) übergibt `--save-dir=user://ein-shop-zwei-welten` unterhalb der normalen Godot-Ablage. Die aktuelle Datei heißt `savegame.json`, die letzte gültige Sicherung `savegame.json.bak`. Derselbe Browser, dasselbe Profil sowie gleiches Protokoll, gleicher Host und gleicher Port sind für das Wiederfinden wichtig. Bereits ein Wechsel von `127.0.0.1` zu `localhost` kann zu einer anderen Ablage führen.

Ein begonnener Tag ist erst nach dem Abschluss gespeichert. „Zur Spieleübersicht“ fragt bei einem offenen Tag nach. Beim Schließen oder Neuladen kann der Browser eine eigene Warnung zeigen. Der Browser entscheidet, ob er sie zulässt. Nach erfolgreichem Schreiben stößt das Spiel die Synchronisierung an. Die Seite wartet beim Rückweg kurz, bis die Anzeige „Spielstand wird lokal gesichert …“ verschwindet. Diese kurze Wartezeit garantiert keinen abgeschlossenen Schreibvorgang bei einem Browserabsturz.

Bei blockiertem Speicher warnt die Seite. Privatfenster, das Löschen der Websitedaten oder eine Speicherbereinigung können auch bereits gespeicherte Partien entfernen. Vor dem Schließen im Hauptmenü **Exportieren** wählen, um eine eigene JSON-Kopie zu behalten. Über **Spielstand importieren** kann dieselbe Datei in Windows oder im Browser wieder eingelesen werden. Die Auswahl ist auf 8 MiB begrenzt. Das Spiel prüft die Daten vor der Übernahme und fragt vor dem Ersetzen nach. Der Dateiinhalt bleibt lokal.

Die Web Locks API lässt pro Browserprofil und Website nur einen aktiven Spieltab zu. Die Sperre gilt über Versions- und Sprachwechsel hinweg. Ein zweiter Tab zeigt einen Hinweis, bevor er die Engine oder das Paket lädt. Nach dem Schließen des ersten Tabs „Erneut versuchen“ wählen. Fehlt die Sperrfunktion, startet das Spiel vorsichtshalber nicht.

## Einbindung bei Oneko’s Work

Das Paket bietet nur die Einbindung für das Spiel. Bestehende Navigation, Sprachauswahl, Kontofunktionen und Hinweise der Website bleiben beim Betreiber.

1. Den Inhalt von `spiele/ein-shop-zwei-welten/` unter dem gleichnamigen stabilen Webpfad bereitstellen. Zusätzlich die passende Datei `EinShopZweiWelten-0.13.0-windows-x64.zip` aus `build/windows/` in denselben Webordner legen. Die Website kann die Windows-Datei auch über eine entsprechende Serverregel ausliefern.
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

## Lokale Prüfung von 0.13.0

Am 20. Dezember 2026 liefen die Tests mit Chrome 159, Microsoft Edge 159, Firefox 162 und WebKit 27.2 unter Windows. Für Firefox und WebKit wurden die Browser von Playwright verwendet. Die Prüfung mit Safari auf Apple-Geräten steht aus. Die lokale Testumgebung verwendete einen eigenen Port und getrennte Browserprofile.

| Test | Ergebnis |
| --- | --- |
| Neues Spiel, Omas Brief, Tab schließen und wieder öffnen | Alle Felder des gespeicherten Spielstands stimmen überein. |
| Zweiter Tab, beschädigte und übergroße Datei, abgebrochener Import | Die bestehende Partie blieb unverändert. |
| Altes Format und Übertragung | Format 10 wird mit erhaltenen Kassen und Buchungen eingelesen. Nach dem Wechsel von Windows zum Browser und zurück stimmt der vollständige Stand aus Format 11 überein. |
| Zwei Welten | Nach 27 Besuchen folgt der Wochenmarkt in der Fantasywelt an Tag 14. Alle vier Browser liefern beim Abschluss dieselbe JSON-Datei wie die native Spiellogik. |
| Abrechnung | Beide Reihenfolgen an Tag 366 liefern jeweils alle Felder der Windows-Referenz und das gute Ende. |
| Abbruch und Speicherung | Die Rückkehr zur Spieleübersicht lässt sich während eines Besuchs abbrechen oder bestätigen. Ist IndexedDB gesperrt, erscheinen ein Hinweis und die Möglichkeit zum Dateiexport. |

Zusätzlich wurde in Chrome bei 960 × 540 die englische Karte geöffnet, die Übertragung der WebAssembly-Datei absichtlich unterbrochen und das Laden über „Erneut versuchen“ erfolgreich abgeschlossen. Nach Rückkehr zur englischen Übersicht, vollständigem Browserneustart und Öffnen der deutschen Spielseite stimmte der gespeicherte Stand überein. In Chrome und Edge wurde der Vollbildschalter geprüft.

Die 40 Dateien im entpackten Webarchiv stimmten mit dem Buildverzeichnis überein. Der lokale HTTP-Test prüfte den Inhalt von WebAssembly, Spielpaket und beiden Startskripten unkomprimiert sowie mit gzip und Brotli. Für das Spiel einschließlich Hülle und Vorschauen ergeben sich **55,09 MB roh**, **25,51 MB mit gzip** oder **23,63 MB mit Brotli**. Das Archiv für die Bereitstellung enthält alle drei Varianten und ist deshalb größer.

### Browsertest wiederholen

Zuerst den Web-Build erstellen und das [Spielprojekt importieren](entwicklung.md). Das [Werkstattbuchskript](../tools/qa_journal.gd) spielt die Begegnungen durch und erzeugt die Vergleichsstände. Der [Browsertest](../tools/qa_web.cjs) startet selbst einen lokalen Server und nutzt einen eigenen Browserkontext. Die Beispiele installieren nur die Testwerkzeuge in einem getrennten Ordner. Chrome und Edge müssen als lokale Browser verfügbar sein.

```powershell
$qa = Join-Path (Get-Location) 'build/qa/web-0130'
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

Als viertes Argument akzeptiert das Skript einen Spielstand aus 0.12.0. Ohne diese Datei erzeugt es eine Kopie der Referenzpartie im alten Format. Für einen abweichenden Browserpfad lässt sich vor dem jeweiligen Einzelaufruf `SHOP_QA_BROWSER` setzen, für den Testport `SHOP_QA_PORT`. Im lokalen Test mit Chrome wurde zusätzlich ein Originalspielstand aus 0.12.0 verwendet.

## Abnahme auf einer Vorschauseite

- Chrome, Edge und Firefox testen, Safari separat prüfen. Übersicht und Spiel jeweils bei 960 × 540 und 1280 × 720 sowie im Vollbild öffnen. Fokus, Texteingabe, Tab, Escape und Scrollen prüfen.
- Auf der Kartenseite dürfen keine `.wasm`- oder `.pck`-Anfragen erscheinen. Auf der Spielseite Ladeanzeige, Verbindungsabbruch und erneuten Start sowie die MIME-Typen und alle drei Übertragungsarten prüfen.
- Neue Partie, erster Verkauf, Weltwechsel, Tag 7 am Markt, Abschluss und erneuter Start im selben Browserprofil. Den letzten abgeschlossenen Tag samt Kassen und Lager vergleichen. Rückweg mit offenem Tag einmal abbrechen, einmal bestätigen.
- Zweiten Tab öffnen. Nur der erste darf spielen. Danach den ersten schließen und im zweiten erneut versuchen. Gesperrten Speicher sowie Privatfenster separat erproben.
- Spielstand aus 0.12.0 übernehmen, beschädigte und übergroße Datei ablehnen, Auswahl und Import abbrechen. Browserexport unter Windows öffnen und in Gegenrichtung testen. Beide Reihenfolgen der Abrechnung und die Ergebnisse bei identischen Entscheidungen vergleichen.

Der lokale Build und die Karten allein ersetzen diese Prüfungen auf dem vorgesehenen Webserver nicht.
