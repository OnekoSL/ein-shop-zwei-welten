# Entwicklung und Windows-Testbuild

**Stand:** 19. Dezember 2026  
**Version:** 0.9.0  
**Engine:** Godot 4.7.2 Standard, `4.7.2.stable.official.ed1daf0bf`  
**Ziel:** Windows x86_64, GDScript, Compatibility-Renderer

Der Prototyp enthält zwei Stadtkarten, vollständige Tagesrunden, Materialeinkauf, Bibliothek, Herstellung, Lager, drei Auslagenplätze je Welt sowie Markt- und Verkaufsabrechnung. Version 0.4.0 ergänzt verborgenes Chaos, Gewöhnung und risikogewichtete Ereignisse, die die berechnete Nachfrage verändern. Ein lokaler Spielstand erhält den vollständigen Zustand an Tagesgrenzen. Die vorläufige Balance steht in den [Handelsregeln 0.3.0](handelsprototyp-0.3.md) und [Chaosregeln](chaoswert.md).

## Spielen

Version 0.9.0 zeigt die Städte und die Werkstatt im [Anime-Bilderbuchstil](bildgestaltung.md). In der **Auslage** öffnet ein Klick auf einen Teppich oder ein Möbel den zugehörigen Platz. **Herstellen** zeigt eine Vorschau der gewählten Materialien. Sechs Händler haben Porträts und beantworten persönliche Fragen. Ihr Ton ändert sich mit dem Ansehen.

**Geschäftsbuch** fasst abgeschlossene Besuche zusammen. Der Filter wählt die besuchte Welt. Jeder Verkauf behält seine Materialkosten in beiden Einkaufswährungen. Die Kurven zeigen das kumulierte Betriebsergebnis pro Währung. Schuldenzahlungen stehen separat unter der Übersicht. **Buchungen** zeigt die einzelnen Tage. **Omas Brief** bleibt in Erbschaftspartien während des Spiels erreichbar. Escape schließt die Leseansicht und erhält laufende Eingaben.

Version 0.8.0 startet mit [Omas Erbe](spielstart-und-geschichte.md). Leicht und Normal sind mit örtlichen Rohstoffen lösbar. Schwer verlangt für das gute Ende den Handel zwischen beiden Welten. Die Schwierigkeit legt die Forderungen fest und bleibt während der Partie unverändert.

Version 0.7.1 erlaubt den [Rohstoffverkauf](handel-und-waehrungen.md#rohstoffe-verkaufen). Beim ursprünglichen Händler eine Menge wählen und den angezeigten Erlös prüfen. **Verkaufen** schreibt die Hälfte des festen Basispreises je Posten in der Einkaufswährung gut. Der Betrag ist sofort verfügbar. Der Händlerbesuch und die Rücknahme werden mit dem Tagesabschluss gespeichert.

Version 0.7.0 ergänzt das Game Over bei Weltchaos 100 einer Welt. Der letzte Tag wird vollständig abgerechnet und gespeichert. Im Bericht führt **Zum Spielende** zum Endbildschirm. **Spielende ansehen** öffnet direkt das gespeicherte Ende.

Version 0.6.0 begrenzt Chaos auf 100, belohnt ungewöhnliche Angebote im Bereich 20 bis 40 bei niedriger Weltunruhe und ergänzt langsame Erholung. Bei Materialhändlern öffnet **Über die Lage sprechen** Hinweise auf die aktuellen Auswirkungen, ohne einen zusätzlichen Tageszug zu verbrauchen.

Version 0.5.0 ergänzt Dumpingprüfung, lokale Vergleichskosten und die ersten Händlerreaktionen. Wiederholte Dumpingangebote verteuern benötigte örtliche Rohstoffe; die neuen Preise gelten ab dem nächsten aktiven Welttag. Regeln und vorläufige Testwerte stehen in [Reputation und Gespräche](reputation-und-gespraeche.md).

Die portable ZIP liegt unter `build/windows/EinShopZweiWelten-0.9.0-windows-x64.zip`. Vollständig entpacken und `EinShopZweiWelten.exe` starten. EXE, PCK und Begleitdateien bleiben zusammen. Eine SHA-256-Datei liegt neben der ZIP. Buildausgaben werden nicht ins Repository übertragen.

1. **Neues Spiel** öffnet die Wahl der Schwierigkeit. Ein vorhandener Stand wird erst nach Auswahl, Bestätigung und erfolgreicher Speicherung ersetzt. Omas Brief kostet keinen Spieltag.
2. **Welt wählen**, ein Gebäude auf der Karte auswählen und mit **Betreten** bestätigen. Damit sind Welt und einziger Besuch für diesen Tag festgelegt. Mit bestehender Auslage führt **Direkt zum Laden** ohne Stadtkarte zum selben Ladenbesuch. Bei fälliger oder bereits erfolgter Abrechnung entfällt diese Möglichkeit.
3. Beim Händler Mengen wählen und kaufen; in der Bibliothek einmal lernen und zusätzliche Rezepte kaufen. Im eigenen Laden zwischen **Herstellen**, **Lager**, **Auslage** und **Markt** wechseln. Zum Ausstellen einen eigenen Prototyp und einen ausdrücklich eingegebenen Preis verwenden. Komma und Punkt mit höchstens zwei Nachkommastellen sind erlaubt.
4. **Runde beenden** zeigt an ruhigen Tagen sofort den Bericht. **Einzelheiten anzeigen** öffnet die Aufschlüsselung. Beim Gläubigerbesuch, bei besonderen Ereignissen, Dumping oder Chaosende bleibt **Weiter zum Tagesabschluss** erforderlich. Nur der besuchte eigene Laden verkauft. Bestückte Auslagen tragen auch an Einkaufstagen zu Chaos und Gewöhnung bei. Erst nach erfolgreichem Speichern werden Verkäufe, Chaos, Gewöhnung und erhöhter Welttag übernommen.
5. **Nächste Runde** öffnet die Weltwahl. Dort sind Kassenstand, Forderung und Fehlbetrag pro Welt sichtbar. **Fortsetzen** lädt die letzte gespeicherte Tagesgrenze oder den noch ungelesenen Brief.
6. **Zur Abrechnung** zieht die jeweilige Schuld zu Beginn von Tag 366 automatisch ein. Bei Nichtzahlung geht der Laden mit seiner Auslage verloren. Das gemeinsame Lager und vorhandenes Restgeld bleiben nutzbar.
7. Nach der ersten Zahlung erlaubt **Für immer hierbleiben** einen freiwilligen Teilerfolg mit Bestätigung. Wer sich erst später entscheiden möchte, wählt **Weiter zur Weltwahl**. Bis zur zweiten Abrechnung öffnet **Zurückkehren** wieder dieselbe Entscheidung. Es gibt keine neuen Handelstage im abgerechneten Laden. Das Hauptmenü öffnet über **Spielende ansehen** jedes [gespeicherte Ende](spielenden.md).

Maus, Tab, Umschalt+Tab, Enter und Leertaste bedienen die Schaltflächen. Escape führt zum Hauptmenü; während einer begonnenen Runde erscheint vorher eine Rückfrage. Fensterschließen verwendet dieselbe Rückfrage. In Dialogen ist zunächst Abbrechen bzw. Zurück fokussiert. An der Weltwahl und nach gespeichertem Tagesabschluss kann man ohne Verlustwarnung verlassen. Startgröße 1280 × 720, Mindestgröße 960 × 540, maximierbar.

Lange Warenlisten und Berichte lassen sich per Mausrad lesen. Ist der Listenbereich per Tab fokussiert, scrollen Pfeiltasten, Bild auf/ab sowie Pos1/Ende. Tab auf ein Eingabefeld oder eine Schaltfläche bringt dieses Element automatisch ins Sichtfeld.

**Erste Verkäufe.** Beide Kassen sind leer. Am ersten Tag unserer Welt den Kiefernstuhl im eigenen Laden für 20 € ausstellen. Am ersten Tag der Fantasywelt den Fichtenstuhl für 15 S anbieten. Beide Male wird das geerbte Exemplar selbst verkauft. Am zweiten Tag jeder Welt aus dem örtlichen Holz und den örtlichen Eisennägeln einen neuen Stuhl herstellen und zum selben Preis ausstellen. Bei diesen Preisen bleiben die beiden neuen Stühle in der Auslage. Die Kassen enthalten jetzt 44 € und 22 S.

## Entwicklungsumgebung einrichten

Die folgenden Befehle im Projektstamm in **PowerShell 7** ausführen. Git ist für die Versionsverwaltung installiert. Für GDScript ist kein .NET-SDK erforderlich.

Für eine neue Arbeitskopie zuerst das öffentliche Repository klonen:

```powershell
git clone https://github.com/OnekoSL/ein-shop-zwei-welten.git
Set-Location ein-shop-zwei-welten
```

```powershell
pwsh -NoProfile -File .\tools\setup_godot.ps1
```

Das Setup lädt die Standardausgabe von Godot und die offiziellen Exportvorlagen, prüft beide Archive gegen die festgehaltenen SHA-512-Prüfsummen und entpackt die Engine nach `.tools/godot-4.7.2/`. Aus dem Vorlagenarchiv werden nur Windows-x64-Vorlagen sowie deren Versionsdatei nach `%APPDATA%/Godot/export_templates/4.7.2.stable/` installiert. Bereits geladene Archive werden erneut geprüft und wiederverwendet. Beim ersten Aufruf werden etwa 1,37 GB heruntergeladen. Die vorhandenen anderen Godot-Versionen bleiben separat nutzbar.

Quellen: [Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/) und [offizielle Prüfsummen](https://github.com/godotengine/godot-builds/releases/download/4.7.2-stable/SHA512-SUMS.txt).

Editor öffnen:

```powershell
& .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64.exe --editor --path .\game
```

Das vollständige Projekt mit F5 beziehungsweise Godots Startschaltfläche ausführen. Einstieg ist die Szene App.

## Windows-Build erstellen

```powershell
pwsh -NoProfile -File .\tools\build_windows.ps1 `
  -GodotExe .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe
```

Der Engine-Pfad darf absolut sein. Das Skript löst die Projekt- und Ausgabepfade relativ zu seinem eigenen Speicherort auf; auch der Projektpfad mit Leerzeichen funktioniert. Ein falscher Engine-Stand, die .NET-Ausgabe oder eine fehlende Windows-Exportvorlage führen zu Exitcode 1 mit einer Erklärung.

Das Skript importiert das Projekt und verwendet das Profil „Windows Desktop“ für einen Release-Export. Es kontrolliert Exitcode und Godot-Fehlerausgaben. Erst nach erfolgreichem Export wird der versionsbezogene Ausgabeordner ersetzt und mit Lizenzhinweisen, Bedienungsanleitung und BUILDINFO als ZIP verpackt. Vor einem erneuten Build das Programm aus diesem Ausgabeordner schließen. Import- und Exportprotokolle stehen unter `build/windows/logs/`.

`application/config/version` im Godot-Projekt ist die Quelle der Prototypversionsnummer für Menü und Paket. Bei einer Versionsänderung auch die Windows-Versionsfelder im Exportprofil und die mitgelieferte Bedienungsanleitung anpassen.

## Spielstand und Fehlerbehandlung

Standardpfad unter Windows:

```text
%APPDATA%\Godot\app_userdata\Ein Shop, zwei Welten\savegame.json
```

Godots `user://`-Verzeichnis liegt außerhalb der EXE und des Repositorys. Editor und Export desselben Windows-Benutzers teilen standardmäßig diesen Stand. `savegame.json.bak` enthält die vorherige gültige Sicherung; `.tmp` und `.bak.tmp` dienen ausschließlich dem Schreibvorgang.

Der neue Zustand einschließlich Handelsbericht wird zunächst vorbereitet, in eine temporäre Datei geschrieben und geprüft. Nur ein gültiger bisheriger Hauptstand darf die Sicherung ersetzen. Danach wird die neue Datei veröffentlicht. Beim Fehler bleibt die laufende Runde vor dem Abschluss; **Erneut versuchen** speichert denselben vorbereiteten Zustand ohne doppelte Verkäufe oder Tagesfortschreibung. Über **Zurück** lässt sich der Dialog schließen und der ungespeicherte Tag anschließend bewusst verwerfen. Fortsetzen stellt dann auch Geld, Materialien, Lernen, Analyse und Auslagen der letzten gespeicherten Tagesgrenze wieder her.

Fehlende, beschädigte und inkompatible Spielstände werden unterschieden. Fortsetzen ist ohne gültigen Hauptstand deaktiviert. Bei gültiger Sicherung erscheint **Sicherung wiederherstellen**, ebenfalls mit Bestätigung. Es gibt keine automatische Rücksetzung oder stillschweigende Wiederherstellung. Kompatible Spielstände aus 0.2.0 bis 0.7.1 (Formate 1 bis 5) werden beim Laden im Speicher in Format 7 überführt. Sie bleiben im freien Spiel ohne Gläubiger, Brief und Frist. Bei Version 0.8.0 (Format 6) bleiben der bisherige Modus und alle vorhandenen Erbschaftsdaten erhalten. Das Geschäftsbuch beginnt bei allen übernommenen Partien mit dem nächsten abgeschlossenen Tag. Bereits eingetretene Chaosenden gelten weiter. Bestände, Fähigkeiten und gespeicherte Qualitäten bleiben erhalten. Erst der nächste erfolgreiche Speichervorgang ersetzt die Datei und sichert vorher das Original. Unbekannte Material-/Rezept-IDs oder mehr als drei bestehende Auslagenangebote führen zu einer verständlichen Fehlermeldung. Version 0.1.0 hatte keine Spielstände.

## Aufbau und Schnittstellen

- **App** verwaltet die Ansichten, Bestätigungen und die laufende GameSession. Ansichten erhalten eine Kopie des Zustands und senden Benutzerwünsche als Signale; sie ändern keine Bestände direkt.
- **GameSession** beginnt neue Partien in `LETTER`. Normale Tage durchlaufen `WORLD_SELECTION → CITY_MAP → VISIT → EVENT → SUMMARY`. Die erste Abrechnung öffnet `SETTLEMENT`. Ein bezahlter Laden kann zur Entscheidung wieder aufgerufen werden. `resume_journey` führt zur Weltwahl. `stay_here` beendet die Partie mit Teilerfolg. Alle Enden führen zu `GAME_OVER`. `changed` aktualisiert die Ansicht, `save_failed` öffnet den Fehlerdialog.
- **GameState** speichert Geld als ganze Cent und Pfennig sowie die nächsten Welttage. `last_summary` enthält den letzten Handelstag vor einer etwaigen Abrechnung. `ending()` leitet den Endtyp aus Weltchaos und beiden Ergebnissen ab. Ein offener Termin ist keine Niederlage. Das Chaosende hat Vorrang.
- **InheritanceRules** erzeugt die geerbten Waren und speichert Forderungen, Briefstatus und Zahlungsergebnisse. Die Prüfung an Tag 366 arbeitet auf einer Zustandskopie. Brief, Abrechnung und freiwilliger Teilerfolg werden jeweils vor dem Ansichtswechsel gespeichert. Ein Fehler lässt den Ausgangszustand unverändert.
- **SaveService** kapselt Lesen, Validierung, temporäres Schreiben und ausdrückliche Wiederherstellung. Das Speicherverzeichnis ist für Tests austauschbar.
- **CityMap** setzt bedienbare Gebäude über beide Illustrationen. Unruhe färbt die Karte ein und verändert die Lichtpartikel. Visuelle Effekte ändern den Ereigniszufall nicht.
- **WorkshopView** und **FurnitureArt** verwenden dieselben Rezept- und Materialdaten für die drei Auslagenplätze, das Lager und die Vorschau. **ShopEffect** zeichnet Hammer und Münzen. **MerchantPortrait** liest sechs Motive aus einem gemeinsamen Bild.
- **LedgerRules** erzeugt, validiert und summiert Tagesbuchungen. **LedgerView** und **LedgerChart** zeigen Verlauf und Buchungen an. Der direkte Ladenbesuch nutzt `choose_world(id, true)` einschließlich der regulären Preisberechnung.
- **TradeView** stellt Händler, Bibliothek und Ladenregister dar. Auswahl, Preiseingaben, Listenposition und Fokus bleiben bei Besuchsaktionen erhalten. Benutzerwünsche gehen über App an die validierten Session-Aktionen `buy_material`, `sell_material`, `learn`, `buy_recipe`, `craft`, `analyze`, `exhibit`, `withdraw` und `set_price`. Fehler werden über `action_failed` angezeigt.
- **GameCatalog** hält Material-, Rezept-, Händler- und Testparameter zentral. **TradeRules** berechnet Qualität, Wert, Limit, Stückkosten und Abrechnung auf einer Zustandskopie. **MarketRules** berechnet die Nachfrage unabhängig von Finanzierung und Ladenposition.

**Migration älterer Chaoswerte.** Für Formate 1 bis 4 gelten weiterhin die Umrechnungen aus Version 0.6.0. Bestände, Auslagen, Qualität und historische Berichte bleiben erhalten. Weltchaos wird auf 100 begrenzt; Gewöhnung wird proportional auf die neue Materialskala übertragen, angebrochene Gewöhnungsfolgen bleiben erhalten. Erholung beginnt bei 0. Vor Format 3 beginnen Chaos und Gewöhnung bei 0, vor Format 4 das Händleransehen bei 100 ohne Verstöße. Erst erfolgreiches Speichern ersetzt die alte Datei und sichert ihr Original.

**ChaosRules** kapselt Materialrisiken, Warenart-Schlüssel, gedeckelte Auslagensumme, Wachstum, Erholung, Gewöhnung, Zufallsereignisse und Nachfragewirkung. **MerchantDialogue** erzeugt ausschließlich lesende, zustandsabhängige Gesprächshinweise. `end_round` bereitet den Folgezustand mit Tagesbericht und Buchung einmalig vor. Bei `can_combine_event()` ruft die App `finish_event` automatisch auf. Schlägt das Speichern fehl, bleibt derselbe vorbereitete Tag zur Wiederholung erreichbar.

**ReputationRules** bewertet Angebote am eigenen Ladenbesuch: mindestens 20 % unter Produktwert oder unter lokalen Vergleichskosten. Der reguläre Wochenpreis vergleichbarer lokaler Materialien bildet die Kostenbasis ohne Währungstausch oder Rückkopplung aus Aufschlägen. Nach wiederholten Verstößen steigen nur die Preise tatsächlich benötigter örtlicher Rohstoffe. `choose_world` veröffentlicht die neuen Preise; `end_round` bereitet Händlerreaktion, Chaos und Verkauf gemeinsam vor. Regeln und Testwerte: [Reputation und Gespräche](reputation-und-gespraeche.md).

### Speicherformat 7

| Feld | Inhalt |
| --- | --- |
| `inheritance` | Im freien Spiel leer. Sonst `difficulty`, `amounts` in Cent bzw. Pfennig, `letter_read` und je Welt ein Eintrag in `results` mit `open`, `paid`, `lost` oder `abandoned`. |
| `ledger` | `migrated` kennzeichnet übernommene Partien ohne frühere Buchungen. Jede Zeile in `entries` enthält Welt, Welttag, Ort, Ladenumsatz, Rohstoffverkauf, Materialeinkauf, Rezeptkauf und die beiden Herstellungskosten in Cent und Pfennig. |
| `money` | `eur_cent` und `fantasy_pfennig`, nichtnegative Ganzzahlen |
| `event_seed` | Gespeicherter Partiezufall; zusammen mit Welt und Welttag Grundlage des reproduzierbaren Ereigniswurfs |
| `inventory` | `materials`: Material-ID → positive Anzahl; `prototype_ids`: eindeutige Exemplar-IDs |
| `prototypes` | Exemplar-ID → `recipe_id`, `material_ids`, gespeicherte `quality`, `created_order`, `analyzed` |
| `next_prototype_id` | Fortlaufender Zähler für eindeutige IDs und die feste Erstellreihenfolge |
| `skills`, `recipes` | Gemeinsame Fähigkeitswerte und eindeutige bekannte Rezept-IDs |
| `worlds` | Genau `real` und `fantasy`, jeweils `day` ab 1, `display`, `price_week`, aktuelle `prices`, `chaos` (0 bis 100), `recovery_days` (0 bis 2), `familiarity`, `reputation` und `dumping_materials` |
| `familiarity` | Rezept plus sortierte Material-IDs → dauerhafte `reduction` und unvollständige `streak` (0 bis 2) |
| `reputation`, `dumping_materials` | Verborgenes örtliches Händleransehen 0 bis 100 sowie Material-ID → erfasste Dumping-Angebotstage (1 bis 6, gedeckelt) |
| Auslagenplatz | Drei feste Einträge je Welt; `null` für leer, sonst `prototype_id` und lokaler `price_minor` in Cent/Pfennig |
| `last_summary` | Anfangs leer; später Welt, Ort, abgeschlossener Tag, `start_money`, `end_money`, `transactions`, `sales`, `costs`, `income`, `event_id`, interne `chaos`-Diagnose und `dumping` mit Angeboten/Prüfgründen sowie neu erhöhten Materialien. Alte migrierte Berichte bleiben ohne neue Felder lesbar. |

Validierung prüft Pflichtfelder, Katalog-IDs, Typen, Wertebereiche, Preislisten, Handelsbericht, eindeutige Erstellreihenfolge und Exemplarzuordnung. Jedes gebaute Exemplar gehört genau einem Lager-/Auslagenplatz; verwaiste oder mehrfach zugeordnete Exemplare werden abgewiesen. Ganzzahlige JSON-Zahlen werden nach dem Laden in Integer überführt; ältere gebrochene Qualitätswerte bleiben erhalten. Technische Obergrenze numerischer Zustandswerte: 10¹²; keine Spielbalancegrenze. Orts-IDs: `shop`, `smith`, `sawmill`, `tailor`, `library`.

Git führt Quellen, Ressourcen, UID-Dateien, Dokumentation und Werkzeuge. `.tools/`, `game/.godot/`, `build/` und `tmp/` sind ausgeschlossen. Das öffentliche Repository ist [OnekoSL/ein-shop-zwei-welten](https://github.com/OnekoSL/ein-shop-zwei-welten); `main` folgt `origin/main`.

## Prüfungen wiederholen

Zustands- und Speichertests ohne Fenster:

```powershell
$qaScript = (Resolve-Path .\tools\qa_state.gd).Path
$qaOutput = Join-Path (Get-Location) 'build\qa\state'
& .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe --headless --path .\game --script $qaScript -- $qaOutput
```

Diese Prüfung erzeugt pro Lauf einen eigenen Unterordner mit `report.json`. Ein absichtlich blockierter Verzeichnispfad erzeugt die erwartete Godot-Meldung `Could not create directory`; der Test prüft, dass diese Situation korrekt abgefangen wird. Maßgeblich sind Bericht und Exitcode.

Handelsregeln, Session-Aktionen und Migration ohne Fenster:

```powershell
$qaScript = (Resolve-Path .\tools\qa_trade.gd).Path
$qaOutput = Join-Path (Get-Location) 'build\qa\trade'
& .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe --headless --path .\game --script $qaScript -- $qaOutput
```

Oberflächenprüfung mit echtem Renderer und Viewport-Eingabeereignissen:

```powershell
$qaScript = (Resolve-Path .\tools\qa_ui.gd).Path
$qaOutput = Join-Path (Get-Location) 'build\qa\m3-ui'
& .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe --path .\game --script $qaScript -- $qaOutput
```

Die Prüfung besucht alle zehn Orte und durchläuft Einkauf, Herstellung, Ausstellen, Verkauf, Bibliothek, Analyse und Rezeptkauf. Maus- und Tastaturereignisse prüfen Fokus, Preiseingabe, Scrollen, Bestätigungen, Verwerfen, Speicherfehler und Wiederherstellung. Die Ansichten werden bei 960 × 540, 1280 × 720 sowie maximiertem Fenster geprüft; Tagesphasen zusätzlich bei 1920 × 1080. PNGs und `report.json` liegen im Ausgabeordner. Testspielstände verwenden separate Unterordner. Die Skripte liegen außerhalb des Spiels und werden nicht exportiert; Fehler liefern Exitcode 1. Bilder zusätzlich visuell prüfen.

Release-Exporte werden separat geprüft; sie unterstützen `--script` nicht. Dafür die ZIP außerhalb des Projektordners entpacken, den Editor schließen und mit einem eigenen Test-Speicherordner starten:

```powershell
& .\EinShopZweiWelten.exe --accessibility always -- '--save-dir=C:\Temp\Shop-Testspielstand'
```

Der optionale Spielparameter `--save-dir=...` überschreibt ausschließlich das Speicherverzeichnis. Ohne ihn gilt der normale Benutzerpfad. `--accessibility always` aktiviert den Windows-Zugänglichkeitsbaum ausdrücklich für die Bedienprüfung.

Die oben beschriebenen ersten Verkäufe spielen, vollständig beenden und dieselbe EXE mit demselben Speicherordner neu starten. Nach **Fortsetzen** werden 44 € und 22 S erwartet. Beide Welten stehen vor Tag 3, das Materiallager ist leer und beide Stühle stehen in der Auslage. Nach einem abgebrochenen Folgetag muss wieder die letzte gespeicherte Weltwahl erscheinen.

## Änderung und Prüfung 0.9.0

Alle 7.785 Prüfungen bestanden. 5.095 davon betreffen die Oberfläche. Die weiteren Prüfungen verteilen sich auf Spielstand (176), Handel (620), Ansehen (116), Chaos (774), Chaosende (206), Erbe (361), Balance (45), Händler (132), Geschäftsbuch (107) und Möbel (153). Beim absichtlich blockierten Speicherpfad tritt wie vorgesehen ein Schreibfehler auf.

Die drei Balancetests erreichten nach je 730 Besuchen beide Zahlungen. Leicht und Normal kamen ohne Importe aus. Auf Schwer wurden an 604 Tagen Importe eingesetzt. Die Ergebnisse entsprachen dem Stand von 0.8.0. Der lange Geschäftsbuchtest spart während des Aufbaus Dateizugriffe ein und prüft am Ende das reguläre Speichern, die Sicherung und das erneute Laden.

Für die Windows-ZIP wurden die Prüfsumme, alle sechs entpackten Dateien und beide Versionsfelder 0.9.0.0 geprüft. Die entpackte EXE startete in zehn isolierten Tests ohne Fenster. Dazu gehörten die Formate 5 und 6, eine neue Partie, laufende Partien und alle vier Spielenden. Kein Start veränderte eine Testdatei.

Elf archivierte Testspielstände aus dem Prüflauf von 0.8.0 ließen sich unverändert einlesen. Geprüft wurden Geld, Lager, Welten, Auslagen, Prototypen, Erbe, Tagesbericht, Fähigkeiten und Rezepte. Das Geschäftsbuch war jeweils leer und als übernommen gekennzeichnet.

```powershell
$engine = (Resolve-Path .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe).Path
$out = Join-Path (Get-Location) 'build\qa\version-090'
foreach ($name in 'state','trade','reputation','chaos','game_over','inheritance','merchants','balance','ledger','furniture','ui') {
    $scriptFile = (Resolve-Path ".\tools\qa_$name.gd").Path
    $mode = if ($name -in 'ledger','furniture','ui') { '--disable-vsync' } else { '--headless' }
    & $engine $mode --path .\game --script $scriptFile -- (Join-Path $out $name)
    if ($LASTEXITCODE -ne 0) { throw "Prüfung fehlgeschlagen bei $name" }
}
```

## Änderung und Prüfung 0.8.0

Insgesamt 6.812 Prüfungen bestanden. 175 betreffen den Spielstand, 620 den Handel, 116 das Ansehen, 774 das Chaos, 206 das Chaosende, 361 das Erbe, 45 die Spielbalance und 4.515 die Oberfläche. Die erwartete Fehlermeldung im Test für den absichtlich blockierten Speicherpfad blieb auf diesen Test beschränkt. Die Prüfungen liefen mit eigenen Spielständen unter `build/qa/version-080/`.

Die Bedienprüfung lief mit dem Godot-Renderer. Für den Windows-Export wurden die Datei- und Produktversion 0.8.0.0, die ZIP-Prüfsumme und alle sechs entpackten Dateien geprüft. Die entpackte EXE startete in neun Tests ohne Fenster, darunter mit einem Stand aus Format 5 und gespeicherten Spielenden. Kein Start hat die Teststände verändert.

Zum Wiederholen im Projektstamm nach dem Import die Godot-Prüfungen einzeln oder zusammen ausführen.

```powershell
$gd = (Resolve-Path .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe).Path
foreach ($name in 'state', 'trade', 'reputation', 'chaos', 'game_over', 'inheritance', 'balance') {
    $scriptFile = (Resolve-Path ".\tools\qa_$name.gd").Path
    $output = Join-Path (Get-Location) "build\qa\version-080\$name"
    & $gd --headless --path .\game --script $scriptFile -- $output
    if ($LASTEXITCODE -ne 0) { throw "Fehler in $name" }
}
```

Die drei Testpartien in [qa_balance.gd](../tools/qa_balance.gd) bestehen aus je 730 regulären Tageszügen und zwei Abrechnungen. Der Startbestand ist identisch. Nur auf Schwer werden fremde Materialien verwendet. Die Zahl der Ladentage gilt nach der Aufbauphase. Die tatsächliche Zahlung erfolgt erst zu Beginn des jeweiligen Tages 366.

| Stufe | Ladentage je Woche | Beide Beträge erstmals vorhanden | Rest nach beiden Zahlungen |
| --- | ---: | ---: | ---: |
| Leicht | 5 | Tag 302 | 5.062,40 € und 25,68 GM |
| Normal | 5 | Tag 276 | 26.494,20 € und 215,62 GM |
| Schwer | 6 | Tag 361 | 83.879,94 € und 36,0196 GM |

Die [gesonderte Berechnung der Gewinnobergrenze](gewinnobergrenze.md) prüft 7.560.000 Kombinationen aus Herstellung und Preis. Der Aufruf `node .\tools\qa_fantasy_bound.cjs` benötigt Node.js ohne Zusatzpakete. Für das Spiel selbst und die Godot-Tests ist Node.js nicht erforderlich.

## Änderung und Prüfung 0.7.1

- **Rohstoffe.** Der Rückverkauf verringert den Lagerbestand und erhöht die Kasse sofort. In `last_summary.transactions` erhalten Gutschriften das Merkmal `kind = "material_sale"` und einen positiven Betrag. Einträge ohne dieses Merkmal bleiben Ausgaben. Die Felder `income` und `sales` beschreiben weiterhin nur den eigenen Laden. Speicherformat 5 bleibt erhalten.
- **Neugier.** Bei einem ungewöhnlichen Angebot werden 120 % der Nachfrage kaufmännisch gerundet. Bei negativen Ereignissen bleiben die bisherigen Abrundungen erhalten. Der Küchenstuhl aus Mondholz und magischen Nägeln für 80 € findet nun bei Neugier vier statt drei Käufer. Tageslimit und Finanzierung gelten weiter.
- **Preise und Tagesbilanz.** Bei einem bestehenden Angebot zeigt die Auslage während der Eingabe den gültigen Preis. Erst **Preis setzen** übernimmt die Änderung. Die Bilanz verwendet pro Währung den Endbestand abzüglich des Anfangsbestands. Jede Verkaufszeile nennt den abgerechneten Stückpreis.

Im frisch importierten Testprojekt bestanden **5.798 Prüfungen**. Davon entfielen 173 auf Zustand und Speichern, 620 auf Handel, 774 auf Chaos, 116 auf Ansehen, 206 auf das Spielende und 3.909 auf die Oberfläche. Die erwartete Fehlermeldung zum absichtlich blockierten Speicherpfad blieb auf den zugehörigen Test beschränkt. Geprüft wurden alle 18 Rohstoffe, beide Währungen, Mengen- und Geldgrenzen, Abbruch, erneutes Speichern und Laden sowie die Anzeige gültiger Preise und Beträge. Die Oberflächenprüfung nutzte den Godot-Renderer. Berichte liegen unter `build/qa/version-0.7.1/final/`.

**Nachspielbar ab einem neuen Spiel.** 20 Posten Kiefer und 25 Posten Fichte kaufen, die Tage abschließen und neu laden. Bei 0 € und 0 S zwei Posten Kiefer an das Sägewerk zurückverkaufen. Von den 5 € beim nächsten Besuch für 3 € Eisennägel kaufen. Einen Küchenstuhl herstellen und für 20 € ausstellen. Die 2 € Restgeld reichen für keine weitere Produktion. Der Prototyp selbst wird verkauft. Der gespeicherte Endbestand beträgt 22 € und 0 S.

Der Windows-Export wurde mit Dateiversion 0.7.1.0, ZIP-Prüfsumme und Inhaltsvergleich aller sechs Dateien geprüft. Die exportierte EXE startete ohne Fenster mit leerem Speicherordner und drei isolierten Testständen aus 0.7.0, nach Rohstoffverkauf und nach Chaosende. Sie veränderte keine Datei der Testpartien. Das Laden in die jeweils erwartete Phase wurde separat mit der Entwicklungsengine geprüft. Zusammenfassung unter `build/qa/version-0.7.1/release/report.json`.

## Änderung und Prüfung 0.7.0

Weltchaos 100 in mindestens einer Welt beendet die gesamte Partie. Angebotschaos 100 allein reicht nicht. Der letzte Tag wird mit unveränderten Handels-, Ereignis-, Gewöhnungs- und Reputationsregeln vollständig abgerechnet und atomar gespeichert. Auf den abschließenden Tagesbericht folgt über **Zum Spielende** die Phase `GAME_OVER`. Weitere Spielaktionen sind gesperrt. **Spielende ansehen** lädt verlorene aktuelle oder ältere kompatible Partien direkt zum Endbildschirm; Format 5 bleibt unverändert.

Der Endbildschirm nennt alle betroffenen Welten, zeigt keine internen Chaoszahlen und bietet Hauptmenü sowie bestätigtes neues Spiel. Der Tastaturfokus beginnt auf dem Hauptmenü. Ein Neustart aus der laufenden Spielansicht erzeugt die Folgeansicht nur einmal, sodass verzögerte Fokusaufrufe keine bereits entfernten Steuerelemente treffen.

- Game-Over-Prüfung: **206 bestanden, 0 fehlgeschlagen**. Übergang 99 auf 100 in beiden Welten bei eigenem Laden und Händlerbesuch, vollständige Schlussabrechnung trotz ruhigem Ereignis, alle gesperrten Folgeaktionen, Erholung unterhalb der Grenze, Laden der Formate 3/4/5, zwei betroffene Welten, Verwerfen, Speicherfehler und erfolgloser Neustart geprüft.
- Oberflächenprüfung: **3.384 bestanden, 0 fehlgeschlagen**, ohne Laufzeitfehler im abschließenden Lauf. Tagesbericht vor Game Over, beide Welten, Anzeige beider betroffener Welten, Speichern mit Wiederholung, Laden, Tastaturfokus, Escape und Neustart mit Abbrechen/Bestätigen bei 960 × 540 und 1280 × 720 geprüft. Neue Endbildschirme und letzter Bericht visuell kontrolliert. Bericht: `build/qa/game-over-0.7.0-ui-final/report.json`. Zusammen mit den folgenden Logikprüfungen sind **4.974 Prüfungen bestanden**. Die interaktive Prüfung verwendet den Renderer der Entwicklungsengine.
- Chaos-/Gesprächsprüfung: **757 bestanden, 0 fehlgeschlagen**.
- Dumping-/Reputationsprüfung: **116 bestanden, 0 fehlgeschlagen**.
- Handelsprüfung: **338 bestanden, 0 fehlgeschlagen**.
- Zustands-/Speicherprüfung: **173 bestanden, 0 fehlgeschlagen**; erwartete Meldung für den absichtlich blockierten Pfad.
- Projektimport und Windows-Export erfolgreich. Separat entpackte EXE mit isolierten leeren und bereits verlorenen Spielständen im Headless-Modus gestartet; keine Laufzeitfehler, gespeicherte Niederlage beim Start nicht verändert. ZIP-SHA-256 und Dateiversion 0.7.0.0 geprüft. Bericht: `build/qa/release-0.7.0-ec9629c93dbc4ba08b9941fa4313d4d8/report.json`.

Gezielte Prüfung wiederholen:

```powershell
$qaScript = (Resolve-Path .\tools\qa_game_over.gd).Path
$qaOutput = Join-Path (Get-Location) 'build\qa\game-over'
& .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe --headless --path .\game --script $qaScript -- $qaOutput
```

## Änderung und Prüfung 0.6.0

Angebots- und Weltchaos sind auf 100 begrenzt. In beiden Welten erreicht ein besonders ungewöhnlicher Polsterstuhl 36; drei solche Ausstellungsstücke erreichen die gedeckelte Summe 100. Angebotschaos 20 bis 40 bringt bei aktualisiertem Weltchaos höchstens 40 vorläufig 20 % mehr Nachfrage für noch ungewöhnliche Angebote. Negative Ereignisse beginnen oberhalb von 40, Untersuchungen oberhalb von 70. Bei niedrigerem Angebot sinkt Weltchaos nach drei aufeinanderfolgenden aktiven Welttagen um 1. Die andere Welt pausiert. Ein automatisches Chaos-Spielende bleibt offen.

Materialhändler erklären über **Über die Lage sprechen** Aufmerksamkeit, Misstrauen, Gewöhnung, Erholung und Dumpingreaktionen. Gespräche zeigen keine internen Zahlen und verändern den Zustand nicht. Format 5 ergänzt Erholungszähler und versionierte Diagnosen; historische Ereignisse behalten ihre damalige Berechnung.

- Chaos-/Gesprächsprüfung: **757 bestanden, 0 fehlgeschlagen**. Gesamte Ereigniskurve, Bandgrenzen, Obergrenzen beider Welten, Nachfragebonus, vollständige Erholung, unterbrochene Folgen, Weltpause, Migration alter Ereignisse und Gewöhnung sowie fehlgeschlagene Speicherung geprüft.
- Dumping-/Reputationsprüfung: **116 bestanden, 0 fehlgeschlagen**.
- Handelsprüfung: **338 bestanden, 0 fehlgeschlagen**.
- Zustands-/Speicherprüfung: **173 bestanden, 0 fehlgeschlagen**; erwartete Meldung für den absichtlich blockierten Pfad.
- Oberflächenprüfung: **3.095 bestanden, 0 fehlgeschlagen**, einschließlich Gesprächen bei allen sechs Materialhändlern, Tastaturbedienung und fünf Ereignisarten beider Welten bei 960 × 540 und 1280 × 720. Neue Gesprächs- und Neugieraufnahmen visuell kontrolliert. Bericht: `build/qa/chaos-0.6.0-ui/report.json`.
- Insgesamt **4.479 Prüfungen bestanden**. Projektimport und Windows-Export erfolgreich. Separat entpackte EXE mit isoliertem Speicherpfad fehlerfrei im Headless-Modus gestartet; Dateiversion 0.6.0.0 und ZIP-SHA-256 geprüft. Startbericht: `build/qa/release-0.6.0-711eaca75ac448e599d9fde6874c90f8/report.json`. Interaktive Bedienprüfung erfolgte mit dem Renderer der Entwicklungsengine.

## Änderung und Prüfung 0.5.0

Dumping wird erkannt, wenn ein Angebot höchstens 80 % des örtlichen Produktwerts kostet oder streng unter den lokalen Vergleichskosten liegt. Importierte Materialien werden dafür durch lokale Materialien derselben Gruppe mit nächstliegendem Qualitätsbeitrag bewertet. Es gibt keine Währungsumrechnung. Händler reagieren gezielt auf tatsächlich benötigte lokale Rohstoffe; Preisaufschläge ändern weder die Vergleichsschwelle noch die schon laufende Abrechnung.

Vorläufige Testbalance: pro betroffenem Öffnungstag ein Rufpunkt weniger und höchstens eine Warnung je Rohstoff; ab der zweiten Warnung +10 Prozentpunkte bis maximal +50 %. Bestehende Verstöße werden bei fairen Preisen nicht weiter erhöht. Erholung und weitere Eskalation folgen später. Format 4 migriert Formate 1 bis 3 und übernimmt bestehendes Chaos und gespeicherte Ereignisse.

- Dumping-/Reputationsprüfung: **116 bestanden, 0 fehlgeschlagen**. Grenzen bei exakt 80 % und Kostengleichheit, lokale Materialvergleiche, doppelte Angebote, Nullabsatz, tatsächliche Einkaufs-/Produktionskosten, Wochenwechsel, Weltisolation, Obergrenzen, Format-3-Migration und Speicherfehler geprüft.
- Handelsprüfung: **338 bestanden, 0 fehlgeschlagen**.
- Chaosprüfung: **228 bestanden, 0 fehlgeschlagen**.
- Zustands-/Speicherprüfung: **173 bestanden, 0 fehlgeschlagen**. Die absichtlich blockierte Verzeichniserstellung erzeugt wie vorgesehen eine Fehlermeldung.
- Oberflächenprüfung: **2.349 bestanden, 0 fehlgeschlagen**. Dumpingberichte, betroffene Rohstoffe, Händlerhinweise und tatsächliche Abbuchungen in beiden Welten bei 960 × 540 und 1280 × 720 geprüft; bestehende Tagesphasen auch groß/maximiert. Neue Berichts- und Händleraufnahmen visuell kontrolliert. Maßgeblicher Bericht: `build/qa/dumping-0.5.0-ui-final/report.json`.
- Projektimport und Windows-Release-Export erfolgreich. ZIP-SHA-256 und Dateiversion 0.5.0.0 geprüft. Separat entpackte EXE mit isoliertem Speicherpfad im Headless-Modus gestartet und fehlerfrei beendet. Interaktive Bedienung mit dem Renderer der Entwicklungsengine geprüft.

Domänenberichte liegen unter `build/qa/dumping-0.5.0-{reputation,trade,chaos,state}/`. Die gezielte Prüfung wird so wiederholt:

```powershell
$qaScript = (Resolve-Path .\tools\qa_reputation.gd).Path
$qaOutput = Join-Path (Get-Location) 'build\qa\reputation'
& .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe --headless --path .\game --script $qaScript -- $qaOutput
```

## Änderung und Prüfung 0.4.0

Chaoslogik gemäß E-083 bis E-085 mit Materialwerten je Zielwelt, täglichem Wachstum um höchstens 1, Dreitagesgewöhnung und vier Ereignisarten umgesetzt. Schlechte Ereignisse lassen 80 %, 50 % oder 0 % der berechneten Nachfrage übrig. Werte bleiben verborgen; Materialpunkte und Wahrscheinlichkeiten sind Testbalance. Kein automatischer Rückgang, keine Preisangleichung, Reputation oder Chaos-Verlustgrenze in diesem Schritt.

- Chaosprüfung: **228 bestanden, 0 fehlgeschlagen**, einschließlich 5.500 Kombinationen aus Risiko und Wurf, Nullnachfrage, doppelten Angeboten, Unterbrechung, neuen identischen Exemplaren, Weltpause, Prototypverkauf, Format-2-Migration und atomarem Speichern.
- Handelsprüfung: **338 bestanden, 0 fehlgeschlagen**, einschließlich Küchenstuhlbeispiel und Format-1-Migration.
- Zustands-/Speicherprüfung: **173 bestanden, 0 fehlgeschlagen**; die absichtlich blockierte Verzeichniserstellung erzeugt wie vorgesehen eine Fehlermeldung.
- Oberflächenprüfung: **2.053 bestanden, 0 fehlgeschlagen**. Alle vier Ereignisse in beiden Welten bei 960 × 540 und 1280 × 720, Tagesphasen zusätzlich groß/maximiert. Ereignis- und Berichtsaufnahmen visuell geprüft.
- Projektimport und Windows-Release-Export erfolgreich. ZIP-SHA-256 und Dateiversion 0.4.0.0 geprüft. Die separat entpackte EXE startet mit isoliertem Speicherpfad im Headless-Modus und beendet sich fehlerfrei; interaktive Bedienung wurde mit dem Renderer der Entwicklungsengine geprüft.

Berichte liegen unter `build/qa/chaos-0.4.0-{chaos,trade,state,ui}/`. Die gezielte Chaosprüfung wird so wiederholt:

```powershell
$qaScript = (Resolve-Path .\tools\qa_chaos.gd).Path
$qaOutput = Join-Path (Get-Location) 'build\qa\chaos'
& .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe --headless --path .\game --script $qaScript -- $qaOutput
```

## Änderung und Prüfung 0.3.3

Auch die Stadtkarte verwendet die Links-/Rechts-Aufteilung. Links stehen Welt, Tag, die gewählte Besuchsstelle sowie Betreten und Hauptmenü. Rechts nutzt die Karte die volle verfügbare Höhe. Die fünf Gebäude bleiben direkt auf der Karte auswählbar; beim Öffnen erhält der eigene Laden den Tastaturfokus. Betreten wird weiterhin erst nach einer Ortsauswahl aktiviert.

Die bestehende Oberflächenprüfung besteht **1.460 Prüfungen ohne Fehler**. Alle zehn Ortsbesuche sowie Ansichten bei Mindestgröße, Startgröße und maximiertem Fenster sind geprüft; Kartenaufnahmen wurden visuell kontrolliert. Bericht: `build/qa/map-sidebar-0.3.3/report.json`. Import, Windows-Release-Export und ZIP-Prüfsumme sind erfolgreich geprüft. Spielregeln und Speicherformat bleiben unverändert.

## Änderung und Prüfung 0.3.2

Besuch und Tagesabschluss nutzen eine Links-/Rechts-Aufteilung. Links stehen Überschrift, Welt/Tag, die Ladenregister und die Tagesnavigation. Rechts erhalten Warenlisten, Herstellungsformular und Handelsbericht die verfügbare Höhe. Eingaben und Aktionen zu einer Ware bleiben bei deren Karte; lange Listen scrollen unabhängig von der linken Navigation. Der Geldbestand bleibt oben sichtbar.

Die bestehende Oberflächenprüfung besteht **1.456 Prüfungen ohne Fehler**. Mausbedienung, Tastaturfokus, Eingaben, Scrollen und Tagesablauf wurden bei Mindestgröße, Startgröße und maximiertem Fenster geprüft. Die Renderer-Aufnahmen wurden visuell kontrolliert; schon bei 960 × 540 passt der Küchenstuhlbau vollständig in die rechte Spalte. Bericht: `build/qa/sidebar-0.3.2/report.json`. Import und Windows-Release-Export sind erfolgreich. Spielregeln und Speicherformat bleiben unverändert.

## Änderung und Prüfung 0.3.1

Neben jedem Verkaufspreisfeld steht dauerhaft die lokale Einheit: € in unserer Welt, S in der Fantasywelt. Das gilt für freie Plätze beim Ausstellen und für bestehende Angebote beim Ändern des Preises. Die Zahl bleibt separat editierbar. Spielregeln und Speicherformat bleiben unverändert; vorhandene Spielstände können fortgesetzt werden.

Die bestehende Oberflächenprüfung besteht mit den zusätzlichen Beschriftungen **1.452 Prüfungen ohne Fehler**. Renderer-Aufnahmen wurden kontrolliert; Bericht: `build/qa/price-currency-0.3.1/report.json`. Projektimport und Windows-Release-Export sind erfolgreich. ZIP und SHA-256-Datei liegen unter `build/windows/`.

## Prüfergebnis 0.3.0

- Handelsprüfungen: **338 bestanden, 0 fehlgeschlagen**. Alle Händler, Rezepte, Lernen, Analyse, Herstellung, Transfer, Preiswechsel, Kundenverteilung, Vorfinanzierung und Prototypverkauf sind enthalten. Das Küchenstuhlbeispiel ergibt nacheinander 40 € / 240 S, 0 € / 360 S und 0 € / 400 S. Zusätzlich geprüft: Migration ohne vorzeitiges Überschreiben, Sicherung des Originals, gefüllte Speicherstände und wiederholter Abschluss nach Schreibfehlern.
- Zustands- und Speicherprüfungen: **172 bestanden, 0 fehlgeschlagen**. Der absichtlich blockierte Speicherordner erzeugt die oben beschriebene erwartete Engine-Meldung.
- Oberflächenprüfungen: **1.443 bestanden, 0 fehlgeschlagen**, keine Godot-Fehlermeldungen. Der maßgebliche lokale Bericht liegt unter `build/qa/m3-ui-verified/report.json`. Warenkarten, Ladenregister, Bibliothek, Analyse und Tagesberichte wurden bei Mindest-/Startgröße und maximiertem Fenster geprüft; Renderer-PNGs zusätzlich visuell kontrolliert. Lange Inhalte bleiben per Scrollen erreichbar.
- Import und Windows-Release-Export erfolgreich. Die ZIP wurde außerhalb des Projekts bei geschlossenem Editor entpackt und gestartet. Eichenholz und magische Nägel wurden über die native Oberfläche gekauft, der Küchenstuhl hergestellt und zu 40 S ausgestellt. Der gespeicherte Abschluss zeigt Nachfrage 6, Limit 5, fünf Verkäufe, 50 € + 50 S Kosten und 200 S Einnahmen: **40 € / 240 S**. Nach vollständigem Beenden und Neustart lädt Fortsetzen die korrekten Welttage **2/3**, Geldbestände und letzte Zusammenfassung. Die JSON-Datei enthält den unveränderten Prototyp mit Qualität 20 und Verkaufspreis 40 S.

Beide nativen Testprozesse wurden sauber beendet: einmal über Fensterschließen, einmal über die Beenden-Schaltfläche. Ihre Fehlerprotokolle sind leer. Neustart und Fortsetzen haben die gespeicherte Datei nicht verändert. ZIP-Prüfsumme und Windows-Dateiversion 0.3.0.0 wurden geprüft.

Die nativen Bedienprüfungen verwenden den Windows-Zugänglichkeitsbaum und Tastatureingaben. Das Werkzeug liefert für dieses Fenster keine nutzbare Bildaufnahme oder Klickgeometrie und meldet bei eingeblendeten Eingabefeldern teils veralteten Fokus. Native Ansichtswechsel und gespeicherte Ergebnisse wurden daher ausdrücklich kontrolliert; Mausbedienung, vollständiger Fokusablauf und Layout sind durch die Renderer-/Viewport-Tests abgedeckt. Geprüft wurde auf dem vorhandenen Windows-Rechner mit NVIDIA GeForce RTX 4060 Ti; weitere PCs und Grafiktreiber sind noch nicht geprüft.

## Historischer Prüfstand 0.2.0

- Zustands- und Speichertests: 171 bestanden, 0 fehlgeschlagen. Enthalten sind 3/2-Tageszähler, alle Orte, unerlaubte Übergänge, doppelte Abschlüsse, gefüllte Bestände, beschädigte/inkompatible Daten, Wiederherstellung und reale bzw. simulierte Schreibfehler.
- Oberflächentests: 586 bestanden, 0 fehlgeschlagen. Alle Tagesphasen, Abbruch-/Neustart-/Wiederherstellungsdialoge, Speicherfehler und gefüllte Auslagen wurden geprüft. PNGs bei Mindest- und Startgröße sowie maximiertem Fenster visuell geprüft.
- Projektimport und Windows-Release-Export erfolgreich. ZIP außerhalb des Projekts entpackt und bei geschlossenem Editor gestartet. Ein Tag wurde über native Windows-Tastatureingaben abgeschlossen; nach vollständigem Beenden und Neustart wurden Weltwahl, Tageszähler 2/1, Geldbestände und letzte Zusammenfassung korrekt geladen. Ein anschließend begonnener und verworfener Folgetag veränderte den Speicherstand nicht. Beide Prozesse wurden sauber über Fensterschließen beendet; die Fehlerprotokolle blieben leer.

Meilenstein 2 ist damit umgesetzt und abgenommen. Die Build-Fehlerfälle des unveränderten Exportskripts wurden bereits in Meilenstein 1 geprüft.
