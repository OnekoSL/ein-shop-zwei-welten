# Entwicklung und Testbuilds für Windows und Web

**Stand 21. Dezember 2026 · Version 0.18.0**

Godot 4.7.2 Standard (`4.7.2.stable.official.ed1daf0bf`), GDScript und Compatibility-Renderer. Windows x86_64 und die [Web-Beta](web-beta.md) verwenden dieselben Spielregeln und dasselbe Speicherformat.

Die beiden Welten haben eigene Kassen, Auslagen und Tageszähler. Lager, Rezepte und Fähigkeiten sind gemeinsam. Die lokalen Kalender bestimmen die [Jahreszeiten](bildgestaltung-jahreszeiten.md) und die [Handwerksfeste](handwerksfeste.md). Die vier [Tischlereien](konkurrenz.md) reagieren auf die Verkäufe der letzten sieben Welttage und entwickeln eigene Modelle. Die Gestaltung ist für die [Städte und die Werkstatt](bildgestaltung.md) sowie den [Wochenmarkt](bildgestaltung-wochenmarkt.md) dokumentiert.

## Spielen

Die portable ZIP unter `build/windows/EinShopZweiWelten-0.18.0-windows-x64.zip` vollständig entpacken und `EinShopZweiWelten.exe` starten. EXE, PCK und Begleitdateien zusammenlassen. Neben der ZIP liegt die SHA-256-Datei.

Im Hauptmenü einen der drei Speicherplätze wählen. Die Karten zeigen die Schwierigkeit und beide Welttage in der Reihenfolge **Unsere Welt / Fantasywelt**. Fortsetzen, Neustart, Sicherung, Import und Export beziehen sich jeweils auf den aktiven Platz. Frühere Spielstände liegen auf Platz 1.

### Vom Erbe zum ersten Verkauf

1. **Neues Spiel** öffnet die Wahl zwischen **Leicht**, **Normal**, **Schwer** und **Unmöglich**. Die Auswahl legt die beiden Forderungen für die ganze Partie fest. Ein vorhandener Stand wird erst nach Bestätigung und erfolgreicher Speicherung ersetzt. [Omas Brief](spielstart-und-geschichte.md) kostet keinen Spieltag.
2. **Welt wählen**, auf der Stadtkarte das gewünschte Gebäude auswählen und **Betreten** drücken. Pro Welttag gibt es einen Besuch. Mit bestückter Auslage führt **Direkt zum Laden** sofort in den eigenen Laden. Diese Abkürzung entfällt bei fälliger oder bereits erfolgter Abrechnung.
3. Im Laden zwischen **Herstellen**, **Lager**, **Auslage**, **Konkurrenz** und **Stammgäste** wechseln. Bei einem offenen Lieferauftrag gibt es zusätzlich **Auftrag**. In der Auslage einen Teppich oder ein Möbel anklicken, ein Lagerstück auswählen und einen Preis in Euro oder Silbergroschen eingeben. Komma oder Punkt und bis zu zwei Nachkommastellen sind zulässig. Änderungen eines bestehenden Angebots erst mit **Preis setzen** übernehmen.
4. **Runde beenden** öffnet an ruhigen Tagen sofort den Bericht. **Einzelheiten anzeigen** schlüsselt Verkäufe und Buchungen auf. Unter anderem bei Gläubigerbesuchen, Standmiete, Lieferung, Fristablauf, Dumping oder Chaosende führt **Weiter zum Tagesabschluss** zum gespeicherten Bericht.
5. **Nächste Runde** öffnet die Weltwahl mit Kassenstand, Forderung und Fehlbetrag. Nur die besuchte Welt zählt weiter. **Fortsetzen** lädt die letzte gespeicherte Tagesgrenze oder den noch ungelesenen Brief.

**Erste Verkäufe zum Ausprobieren.** Beide Kassen sind leer. Am ersten Tag unserer Welt den Kiefernstuhl im eigenen Laden für 20 € ausstellen. Am ersten Tag der Fantasywelt den Fichtenstuhl für 15 S anbieten. Beide Male wird das geerbte Exemplar selbst verkauft. Am zweiten Tag jeder Welt aus dem örtlichen Holz und den örtlichen Eisennägeln einen neuen Stuhl herstellen und zum selben Preis ausstellen. Jetzt bleiben beide Stühle in der Auslage. Die Kassen enthalten 44 € und 22 S.

**Waren und Wissen.** Bei Sägewerk, Schmied und Schneider die Menge wählen und den Kauf abschließen. Beim [Rohstoffverkauf](handel-und-waehrungen.md#rohstoffe-verkaufen) zahlt der ursprüngliche Händler für unverbaute reguläre Rohstoffe 50 % des festen Basispreises. In der Bibliothek einmal pro Besuch lernen und zusätzlich Rezepte kaufen. Analyse und Kommunikation lassen sich in der Fantasybibliothek lernen.

**Acht Möbelrezepte.** Zum bekannten Küchenstuhl kommen sieben kaufbare Baupläne. Holztruhe und Beistelltisch benötigen wie der Küchenstuhl je einen Posten Holz und Nägel. Beim Polsterstuhl kommt ein Stoff hinzu. Für die vier neuen Rezepte gelten folgende Voraussetzungen.

| Möbel | Holz | Nägel oder Beschläge | Stoff | Voraussetzung |
| --- | ---: | ---: | ---: | --- |
| Bücherregal | 2 | 1 | – | Bauplan |
| Schreibtisch | 1 | 1 | – | Bauplan und Tischlern ab Stufe 2 |
| Himmelbett | 1 | 1 | 2 | Bauplan |
| Schaukelstuhl | 1 | 1 | 1 | Bauplan |

Alle Mengen sind Materialposten. Bei zwei Posten derselben Gruppe wird eine Materialart gewählt. Beide Posten werden beim Bau verbraucht und bei der Finanzierung weiterer Exemplare berücksichtigt.

### Wochenmarkt und Aufträge

Über **Kalender** neben **Geschäftsbuch** die aktuelle und die kommende Woche beider Welten prüfen. Der Markt findet an den örtlichen Tagen 7, 14, 21 und so weiter statt. Wer an diesem Tag den Markt besuchen möchte, wählt links auf der Stadtkarte **Wochenmarkt** und dann **Betreten**. Der Besuch ersetzt den Ladenbesuch. Die Ladenauslage verkauft an diesem Tag nichts, beeinflusst aber weiterhin Chaos und Gewöhnung.

| Register | Bedienung und Wirkung |
| --- | --- |
| **Marktgasse** | Drei von sechs Händlern bieten drei verschiedene exotische Rohstoffe der Welt an. Pro Ware sind ein oder zwei Posten verfügbar. Jeder Klick auf **Kaufen** legt einen Posten ins gemeinsame Lager. Dafür ist kein Stand nötig. Marktwaren haben keinen Rückkauf. |
| **Mein Stand** | Für 50 € oder 40 S einen Stand für diesen Tag mieten. Maximal drei Lagerstücke auswählen, den Preis festlegen und **Anbieten** drücken. Einkaufen bleibt im selben Besuch möglich. Die Kundschaft zahlt für bevorzugte Möbel bis zu 20 % mehr. Jedes ausgestellte Stück kann einmal verkauft werden. Unverkaufte Möbel kehren abends ins Lager zurück. |
| **Auftrag** | Nach der Miete öffnet sich eine neue Bestellung, sofern verfügbar. **Annehmen**, **Verhandeln** oder **Auftrag ablehnen** wählen. Über **Auftrag beantworten** lässt sich eine ausstehende Entscheidung wieder öffnen. Eine laufende Bestellung hat am Folgemarkt Vorrang. Am letzten Markt vor der Abrechnung gibt es keinen neuen Auftrag. |
| **Stadtfest** | An einem Festtag ein selbst gebautes Möbel aus dem Lager zur Wertung einreichen. Die Teilnahme ist auch ohne Stand möglich. |

Schon ein exotischer Bestandteil macht ein Möbel zum **Einzelstück**. Es lässt sich im eigenen Laden ausstellen oder am Stand anbieten. Ein erfolgreicher Verkauf entfernt das Exemplar und schreibt den vollen Preis gut. Die Materialien sind bereits bezahlt. Ohne Nachfrage bleibt das Einzelstück im Laden ausgestellt.

| Entscheidung | Gesamtpreis in unserer Welt | Gesamtpreis in der Fantasywelt | Lieferfrist |
| --- | ---: | ---: | --- |
| Annehmen | 75 € | 60 S | Bis zum nächsten Markttag einschließlich, sieben örtliche Folgetage |
| Verhandeln | 90 € | 72 S | Bis einschließlich des dritten örtlichen Folgetags |
| Ablehnen | – | – | Keine Verpflichtung |

Ein Viertel des Gesamtpreises fließt sofort als Vorschuss. Der Kalender nennt Möbel, Holzart, Frist und Restzahlung. Je nach Kundenwunsch kann die Bestellung eine Holztruhe oder ein Beistelltisch sein, sobald das passende Rezept bekannt ist. Sonst wird ein Küchenstuhl bestellt. Am ersten Markt wird Eichenholz bzw. Fichtenholz verlangt, am zweiten Ebenholz bzw. Drachenholz. Danach wechseln sich die Holzwünsche ab. Das gewünschte exotische Holz ist am Auftragstag erhältlich. Die Nägel sind frei wählbar.

Ab dem Folgetag in der Auftragswelt im eigenen Laden **Auftrag → Aus dem Lager liefern** wählen. Ein passendes vorhandenes Exemplar genügt. Auch Herstellung und Lieferung im selben Ladenbesuch sind möglich. Eine noch gültige Bestellung kann am nächsten Markt ohne erneute Standmiete abgegeben werden. Die Lieferung entfernt das Möbel und bringt die Restzahlung. Bei Verzug bleibt der Vorschuss erhalten, der Auftrag verfällt und das örtliche Ansehen sinkt um bis zu fünf Punkte.

### Jahreschronik und Rathausmappe

**Kalender → Jahreschronik** zeigt die [acht Wochen](jahresereignisse.md). Bei einem Ortsbesuch unter **Stadtgeschehen** ein Projekt wählen. An einem späteren Tag derselben Woche persönlich helfen oder einen Materialposten geben. Die [Rathausmappe](werkstattbuch.md#die-rathausmappe) ermöglicht das Nachlesen früherer Kapitel.

### Handwerksfeste und Pokale

Im ersten Jahr finden die vier [Feste jeder Welt](handwerksfeste.md) an den örtlichen Tagen 28, 119, 210 und 301 statt. Der Kalender kündigt Thema und bevorzugtes Material bis zu 14 Tage vorher an. Unter **Wochenmarkt → Stadtfest** ein eigenes Lagerstück auswählen und **Zur Wertung einreichen** drücken. Pro Fest ist ein Beitrag möglich. Die geerbten Stühle sind ausgeschlossen. Das Möbel bleibt im Lager.

Die Jury bewertet Verarbeitung, Material, Originalität und Thema. Bei Gleichstand erhält der Spieler den Vorrang. Der erste Platz bringt einen Pokal und einen der vier neuen Baupläne, sofern noch einer fehlt. Der Bauplan ist in beiden Welten bekannt. Unter **Andenken** im eigenen Laden lassen sich die Ergebnisse lesen und ein örtlicher Pokal aufstellen oder verstauen. Der Pokal belegt keinen Verkaufsplatz.

### Stammgäste und Stadtereignisse

Am dritten und siebten Tag jeder örtlichen Woche kann im eigenen Laden oder am gemieteten Stand ein Gast vorbeischauen. Unter **Stammgäste** zeigen die Porträts den Stand der Bekanntschaft und den Fortschritt durch drei Kapitel je Person. In unserer Welt sind es Oskar, Mina und Tarek, in der Fantasywelt Nela, Kuno und Yuna.

Bei **Holz frei wählbar** genügt jedes passende Möbelstück. Wer den Holzwunsch erfüllt, erhält mehr Geld und gewinnt mehr Vertrauen. **Ablehnen** ist ebenfalls möglich. Je Welt kann neben der Marktbestellung eine persönliche Bitte offen sein. Im Kalender die Frist prüfen und bis einschließlich des siebten Folgetags unter **Stammgäste → Aus dem Lager liefern** das passende Möbel abgeben. Die Bezahlung erfolgt vollständig bei Übergabe. Auf dem Markt braucht man dafür einen gemieteten Stand.

Weltwahl und Stadtkarte zeigen, welche Möbel durch ein örtliches Ereignis heute mehr oder weniger gefragt sind. Im Laden bekommt das erste passende Angebot mit Nachfrage einen Interessenten mehr oder weniger. Eine Hochzeit kann zum Beispiel die Nachfrage nach Stühlen erhöhen. Der Tagesbericht nennt die Auswirkung. Waren ohne Nachfrage bleiben unverkauft.

### Magische Gäste und Maßanfertigungen

In der Fantasybibliothek **Kommunikation lernen** wählen. An den Fantasytagen 2, 5, 9 und 12 kommen Fenja, Borin, Aelira und Lumi. Danach wiederholt sich der Plan alle 14 Tage. Im eigenen Laden zeigt **Gäste** auch zwischen den Terminen die offenen Aufträge und nächsten Besuche. Nach einem ersten Gespräch kannst du bei bekanntem Rezept die Frist und den Preis festlegen. Am Fälligkeitstag kann noch geliefert werden. Im Kalender und in der Weltwahl sind die Termine sichtbar. Nach der Reparatur der Laterne erfährst du von Lumi mehr über Omas ersten Gast.

Die Spielregeln stehen bei den [Gästen](gaeste-der-anderen-welt.md) und den [Maßanfertigungen](massanfertigungen.md). Die vier Varianten der Werkstatt richten sich nach dem örtlichen Kalender. Die zusätzlichen Effekte und die Lupe an den ausgestellten Möbeln verwenden keine Zufallszahlen der Spielsimulation.

### Werkbank und Trödel

Lerne **Reparatur** in der Fantasybibliothek. Unter **Werkbank** kannst du ein Erinnerungsstück untersuchen und einen von zwei Werkstoffen auswählen. Der [Ablauf](restaurierungen.md) erklärt die vier persönlichen Gefallen, die Käufe bei Jost, Untersuchung, Reparatur und Dekoration. Mit der Buchseite **Der erste Besucher** wird im Fantasyladen die kleine Tür verfügbar.

### Verzauberung und Farnblatt

Lerne **Verzauberung** in der Fantasybibliothek. In beiden Läden öffnet **Werkbank → Verzaubern** die [persönlichen Aufträge](verzauberung.md). Vor der Übergabe kannst du beide Varianten ansehen und anhören. Das Wiedersehen zählt beim nächsten Besuch im selben Laden. Für [Omas Farnblatt](werkstattbuch.md#das-silberne-farnblatt) brauchst du die letzte Seite der Rathausmappe.

### Konkurrenz und Gewöhnung

Im Laden und auf dem Markt führt **Konkurrenz** zu den Preisen der beiden Geschäfte. Ein Hinweis vor der Ortswahl kündigt eine Rabattaktion oder eine Bitte um Holz an. Eine Antwort ist freiwillig. Auf dem Markt kann man auch ohne Standmiete mit beiden Personen sprechen.

Nach einem erfolgreichen Modell entwickelt die [Konkurrenz](konkurrenz.md) eine eigene Variante. Wer den Bauplan teilt, sieht die gemeinsame Variante früher im Angebot. Wer ihn behält, verzögert den Nachbau. Weitere Besuche betreffen ein Hochzeitsgeschenk, einen Restposten, die Untersuchung eines fremden Rohstoffs und ein Unwetter vor dem Fest. Unter **Konkurrenz · Besuch** stehen Materialabgaben, Kaufkosten und die betroffenen Beziehungen. Die Runde lässt sich auch ohne Antwort beenden.

In der Fantasybibliothek **Analyse** lernen und im Lager ein Möbelstück untersuchen. Steht ein importiertes Stück mehrere Tage in der Auslage, kann sein Importaufschlag sinken. Die Analyse zeigt den ursprünglichen und den heutigen Wert. Der gesetzte Verkaufspreis bleibt bestehen. Der [Vergleich der Handelspläne](gewinnobergrenze.md) zeigt den Effekt auf den Jahresgewinn.

### Omas Werkstattbuch

Nach Omas Brief steht oben das [Werkstattbuch](werkstattbuch.md) zur Verfügung. Lesen kostet keinen Tag. Unter **Erinnerungen** erscheinen beim Tagesabschluss einmalig Seiten zum ersten Möbelverkauf, zum ersten eigenen Bau, zum ersten Bau nur mit örtlichen Materialien und zum ersten Wochenmarktbesuch. Ein Hinweis im Tagesbericht öffnet die neuen Einträge.

In der **Auslage** unserer Welt interessiert sich Oskar für einen Küchenstuhl oder Polsterstuhl mit magischen Nägeln. In der Fantasywelt fragt Yuna nach einer Holztruhe mit Edelstahlnägeln. **Handwerk vorführen**, **Ausweichen** oder **Stück ins Lager legen** bestimmen das spätere Gespräch. Die letzte Antwort entfernt das Möbel sofort aus der Auslage. Die Frage darf auch offenbleiben. Nach einer Antwort folgt das Wiedersehen beim nächsten Besuch desselben Ladens. Beide Geschichten zusammen erschließen eine gemeinsame Erinnerung.

Nach der Seite **Die Messingschwalbe** kann der Spieler unter **Andenken** Omas Laterne wieder zusammensetzen. Für Oskars Schlagwerk werden in unserer Welt je ein Posten Bernstein und Edelstahlnägel benötigt, für Yunas Irrlicht in der Fantasywelt je ein Posten Sternenkristall und Feenseide. Beide Bauteile sind in beliebiger Reihenfolge möglich. Nach beiden Tagesabschlüssen kann man die Laterne bei einem weiteren Ladenbesuch in einer der beiden Welten aufhängen. Sie leuchtet in beiden Werkstätten und ergänzt die Schlussseite. Sie ist keine Siegbedingung.

Nach einer Analyse führt **Wert und Absatz im Werkstattbuch** zum passenden Eintrag. Die **Warenanalyse** vergleicht für jede Welt den Anfangswert, den aktuellen Wert und den letzten tatsächlich erfassten Wert. Sie zeigt die jüngsten fünf analysierten Angebote, auch bei null Verkäufen. Am Ende ergänzt das Buch die Abrechnung um persönliche Erinnerungen. Alle bisherigen Spielenden bleiben ohne die Gespräche erreichbar.

### Geschäftsbuch und Spielende

Im **Geschäftsbuch** eine Welt oder **Beide Welten** und den Zeitraum **Gesamt**, **7 Tage** oder **28 Tage** wählen. Die Zeiträume zählen die zuletzt abgeschlossenen Tage jeder Welt getrennt. Bei sieben Tagen können so bis zu 14 Besuche erscheinen.

- **Übersicht** zeigt Einnahmen, Ausgaben und Betriebsergebnis pro Währung. Auch beim Filtern nach einer Welt können Herstellungskosten aus beiden Kassen stammen. Standverkäufe, Aufträge und Standmieten werden getrennt ausgewiesen. Persönliche Lieferungen zählen zu den Aufträgen.
- **Produkte** ordnet die Varianten aus Rezept und Materialien nach verkaufter Stückzahl. Bei unterschiedlichen Ergebnissen sind stärkster und schwächster Absatz markiert. Zu jedem Preis stehen die Angebote und Verkäufe im Laden oder am Stand, einschließlich erfolgloser Angebote. **Ø** zeigt den Absatz je Angebot. Bei 12 Verkäufen aus vier Angeboten sind das 3,00 Stück.
- **Buchungen** zeigt für einen einzelnen Besuch die Beträge und die damaligen Stückpreise. Die Angaben zu Omas Erbe unter der Ansicht bleiben unabhängig vom Zeitraum. Der nötige Tagesgewinn ist der noch fehlende Betrag geteilt durch die verbleibenden Handelstage dieser Welt, auf Cent bzw. Pfennig aufgerundet. Schuldenzahlungen stehen getrennt vom Betriebsergebnis.

**Zur Abrechnung** zieht die jeweilige Schuld zu Beginn des örtlichen Tages 366 automatisch ein. Bei Nichtzahlung geht der Laden mit seiner Auslage verloren. Das gemeinsame Lager und vorhandenes Restgeld bleiben nutzbar. Es gibt keine weiteren Handelstage in der abgerechneten Welt. Leicht und Normal sind mit örtlichen Rohstoffen lösbar. Auf Schwer und Unmöglich erfordert das gute Ende [Handel zwischen den Welten](gewinnobergrenze.md). Auf Unmöglich belaufen sich die Forderungen auf 291.000 € und 3.260 Goldmark.

Nach der ersten Zahlung erlaubt **Für immer hierbleiben** einen freiwilligen Teilerfolg mit Bestätigung. **Weiter zur Weltwahl** verschiebt die Entscheidung. Bis zur zweiten Abrechnung öffnet **Zurückkehren** wieder dieselbe Wahl. Erreicht das Weltchaos in einer Welt 100, endet die gesamte Partie nach dem letzten gespeicherten Tagesbericht. **Zum Spielende** öffnet den Endbildschirm. Im Hauptmenü führt **Spielende ansehen** direkt zum [gespeicherten Ende](spielenden.md).

### Bedienung

Maus, Tab, Umschalt+Tab, Enter und Leertaste bedienen die Schaltflächen. Escape schließt zunächst Kalender, Brief, Werkstattbuch oder Geschäftsbuch und erhält laufende Eingaben. Im Spiel führt Escape zum Hauptmenü. Bei einer begonnenen Runde erscheint vor dem Verwerfen eine Rückfrage, unter Windows auch beim Fensterschließen. In Dialogen ist zunächst Abbrechen bzw. Zurück fokussiert. Die Weltwahl und den gespeicherten Tagesabschluss kann man ohne Verlustwarnung verlassen.

Lange Listen und Berichte per Mausrad lesen. Bei fokussiertem Listenbereich scrollen Pfeiltasten, Bild auf/ab sowie Pos1/Ende. Tab auf ein Eingabefeld oder eine Schaltfläche bringt das Element ins Sichtfeld. Das Windows-Fenster startet mit 1280 × 720, lässt sich maximieren und hat eine Mindestgröße von 960 × 540.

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

## Web-Beta erstellen

Das [Web-Buildskript](../tools/build_web.ps1) benötigt zusätzlich Node.js ohne npm-Pakete. Es entnimmt dem geprüften lokalen Vorlagenarchiv die Webvorlagen ohne Threads. Das [Webprofil](../web/export_presets.cfg) und die verlustbehaftete PNG-Importqualität von 0,85 gelten ausschließlich in der temporären Projektkopie. Das Windows-Profil und die Originalbilder bleiben erhalten.

```powershell
pwsh -NoProfile -File .\tools\build_web.ps1
node .\tools\serve_web.mjs 0.18.0 8080
```

Unter `build/web/` entstehen der Versionsordner, `EinShopZweiWelten-0.18.0-web.zip` und die SHA-256-Datei. Das Paket enthält die Spielseite, komprimierte Dateien, Lizenzen und zwei Sprachkarten für die Website. Der Windows-Download benötigt die separate Windows-ZIP derselben Version. Beide Builds liefern die Schriftlizenz [JOURNAL_FONT.txt](../legal/JOURNAL_FONT.txt) mit. Das Webskript veröffentlicht nichts.

Für die Offline-Vorschau die ZIP entpacken und im entpackten Verzeichnis `node vorschau.mjs` starten. Die [deutsche Spieleübersicht](http://127.0.0.1:8080/de.html#spiele) öffnet das Spiel erst auf Klick. Die Vorschau läuft auf einem lokalen Webserver. Für spätere Besuche dieselbe Adresse und denselben Port verwenden, damit der Browser seine Spielstände wiederfindet.

Die freiwillige **Wochenaufgabe** der Webfassung startet auf dem ausgewählten Platz eine Kampagne auf Normal. Der gemeinsame Startwert ergibt sich aus dem ISO-Wochenjahr und der Kalenderwoche der Geräteuhr in UTC. Nach sieben Tagen je Welt können Spieler ihre Kassen getrennt vergleichen und weiterspielen. Die Ergebnisse bleiben lokal. Einrichtung, Speicherverhalten und Browserprüfungen stehen in der [Anleitung zur Web-Beta](web-beta.md).

## Spielstand und Fehlerbehandlung

Der erste Platz verwendet unter Windows weiterhin den bisherigen Standardpfad.

```text
%APPDATA%\Godot\app_userdata\Ein Shop, zwei Welten\savegame.json
```

Godots `user://`-Verzeichnis liegt außerhalb der EXE und des Repositorys. Editor und Export desselben Windows-Benutzers teilen standardmäßig die drei Plätze. Der Browser speichert die entsprechenden Dateien unter `user://ein-shop-zwei-welten` in seiner lokalen Ablage.

| Platz | Hauptdatei | Letzte gültige Sicherung | Vorgeschlagener Exportname |
| --- | --- | --- | --- |
| 1 | `savegame.json` | `savegame.json.bak` | `EinShopZweiWelten.json` |
| 2 | `savegame-2.json` | `savegame-2.json.bak` | `EinShopZweiWelten-Platz2.json` |
| 3 | `savegame-3.json` | `savegame-3.json.bak` | `EinShopZweiWelten-Platz3.json` |

`last-slot.txt` merkt sich den zuletzt erfolgreich gespeicherten Platz. Die Auswahl einer anderen Karte schreibt keine Daten. Fehlt der Hinweis oder verweist er auf einen leeren Platz, beginnt das Menü auf Platz 1. Dateien mit den Endungen `.tmp` und `.bak.tmp` dienen dem Schreibvorgang.

Der neue Zustand einschließlich Handelsbericht wird zunächst vorbereitet, in eine temporäre Datei geschrieben und geprüft. Nur ein gültiger bisheriger Hauptstand darf die Sicherung ersetzen. Danach wird die neue Datei veröffentlicht. Beim Fehler bleibt die laufende Runde vor dem Abschluss; **Erneut versuchen** speichert denselben vorbereiteten Zustand ohne doppelte Verkäufe oder Tagesfortschreibung. Über **Zurück** lässt sich der Dialog schließen und der ungespeicherte Tag anschließend bewusst verwerfen. Fortsetzen stellt dann auch Geld, Materialien, Lernen, Analyse und Auslagen der letzten gespeicherten Tagesgrenze wieder her.

Fehlende, beschädigte und inkompatible Spielstände werden unterschieden. Ohne gültigen Hauptstand bleibt **Fortsetzen** deaktiviert. **Sicherung laden** verlangt eine Bestätigung. Sind beide Dateien gültig, tauschen sie auf dem gewählten Platz ihre Rollen. Bei ungültigem Hauptstand bleibt die intakte Sicherung erhalten. Die beiden anderen Plätze bleiben unberührt.

### Spielstand übertragen

**Exportieren** liest die gültige Hauptdatei des gewählten Platzes ein. Unter Windows einen anderen Ordner als das Spielstandverzeichnis wählen. Die Datei enthält den bestätigten Zustand einschließlich beider Welten, Geschäftsbuch, Werkstattbuch, Festchroniken und Konkurrenzmodelle. Für die Übertragung gilt eine Grenze von 8 MiB je Datei.

**Spielstand importieren** prüft die ausgewählte JSON-Datei mit demselben Leser wie **Fortsetzen**. Die Vorschau zeigt Zielplatz, Spielmodus bzw. Schwierigkeit und beide Welttage. Erst **Importieren** schreibt die neue Hauptdatei. Ein gültiger bisheriger Hauptstand wird zur Sicherung und ersetzt die ältere Sicherung. Bei Abbruch oder ungültigen Daten bleibt die bisherige Partie erhalten. Eine übertragene Datei lässt sich in beiden Fassungen auf einem beliebigen Platz einlesen.

### Umstieg auf Format 16

`GameState.decode` prüft zuerst das ursprüngliche Format. Die Umstellung erfolgt im Speicher. Erst der nächste erfolgreiche Speichervorgang ersetzt die Datei und sichert das Original. Tageszähler, Materialbestand, Fähigkeiten, Auslagen, Qualitäten, gespeicherte Berichte und bereits eingetretene Spielenden bleiben erhalten. Abrechnung und gespeicherter Spielmodus gelten unverändert weiter.

| Ausgangsversion | Was beim Laden geschieht |
| --- | --- |
| 0.2.0 bis 0.7.1, Formate 1 bis 5 | Die Partie bleibt im freien Spiel ohne Gläubiger, Brief und Frist. Die erste neue Buchung entsteht beim nächsten abgeschlossenen Besuch. |
| 0.8.0, Format 6 | Erbschaft, Fristen und Zahlungsergebnisse bleiben erhalten. Das Geschäftsbuch beginnt beim nächsten abgeschlossenen Besuch. |
| 0.9.0, Format 7 | Bestehende Buchungen einschließlich des bisherigen Übernahmestatus bleiben erhalten. Die neun Felder jeder früheren Zeile behalten ihre Bedeutung. |
| 0.10.0, Format 8 | Bisherige Buchungen, offene Marktaufträge und Fortschritte bei der Erholung des Ansehens bleiben erhalten. |
| 0.11.0, Format 9 | Der Spielstand enthält die Bekanntschaften, persönliche Bitten und die aufgezeichneten Möbelangebote. |
| 0.12.0, Format 10 | Gespeicherte Beziehungen zur Konkurrenz, frühere Angebote, saisonale Ereignisse und vorhandene Analysen bleiben erhalten. |
| 0.13.0, Format 11 | Werkstattbuch, Oskars und Yunas Geschichten, erfasste Analysewerte und alle früheren Buchungen bleiben erhalten. |
| 0.14.0, Format 12 | Die Wettbewerbe, Pokale, Begegnungen und jeder Schritt der Laternenreparatur bleiben erhalten. |
| 0.15.0, Format 13 | Kommunikation, Antworten, Bindungen, offene Maßanfertigungen und die Seite über Lumis ersten Besuch bleiben erhalten. |
| 0.16.0, Format 14 | Alle Werkstücke, Restaurierungen, Dekorationen und Erinnerungen bleiben erhalten. |
| 0.17.0, Format 15 | Die Jahreschronik und die Rathausmappe bleiben erhalten. Mit einer abgeschlossenen Mappe fehlt nur noch die Lektion für Omas Farnblatt. |

Bis einschließlich Format 15 beginnt die Partie ohne erlernte Verzauberung mit leeren Aufträgen und ohne Entscheidung über den freien Platz. Bis einschließlich Format 14 startet die Jahreschronik leer. Vergangene Ereignisse werden nicht nachträglich als gespielt gewertet.

Beim Umstieg aus den Formaten 1 bis 13 sind Werkbank und Dekorationsplätze leer. Reparatur ist noch nicht erlernt.

Alle Formate vor 13 starten ohne Sprachkenntnisse, persönliche Gespräche mit den vier neuen Gästen oder Maßanfertigungen. Eine fertige Laterne kann die neue Erinnerung an Lumi auslösen, sobald Kommunikation erlernt ist.

Bei allen Formaten vor 12 ergänzt das Spiel pro Welt eine leere Festchronik, leere Entwürfe und leere Erinnerungen an die neuen Entscheidungen. Bestehende Beziehungen zu den Tischlereien gelten weiter. Es werden keine Preise für frühere Feste vergeben. Wer die Seite **Die Messingschwalbe** bereits gefunden hat, kann beim nächsten passenden Ladenbesuch an der Laterne arbeiten. Die Umstellung auf drei Speicherplätze erfordert kein Umbenennen alter Dateien.

Bei allen Formaten vor 11 beginnt das Werkstattbuch mit leeren Erinnerungen und ohne gespeicherte Antworten. Frühere Buchungen behalten ihren Inhalt. Das Spiel ergänzt weder nachträgliche Begegnungen noch geschätzte historische Warenwerte. Bereits analysierte Stücke können ihren heutigen Wert anzeigen. Für eine erste historische Messung muss ein analysiertes Angebot abgerechnet werden.

Bei Formaten vor 10 beginnen die Beziehungen zu beiden Tischlereien je Welt neutral. Ein gespeicherter Stadtbericht bleibt erhalten und wird mit der damaligen Ereignisliste geprüft. Bereits bekannte Waren behalten ihre Gewöhnung. Sie kann ab dem nächsten Angebot die Wertberechnung verändern.

Vor Format 9 beginnen beide Welten ohne frühere Bekanntschaften. Alte Buchungen behalten ihre Beträge. Preise und Stückzahlen werden erst für neue Angebote aufgezeichnet. Vor Format 8 beginnen beide Welten mit `order = {}` und `fair_days = 0`. Steht eine Welt beim Laden beispielsweise vor Tag 7 oder 14, ist der Wochenmarkt sofort erreichbar. Für vergangene Tage werden keine Aufträge oder Marktumsätze ergänzt. Unbekannte Material- oder Rezept-IDs und mehr als drei Auslagenplätze je Welt führen zu einer Fehlermeldung. Version 0.1.0 hatte keine Spielstände.

## Aufbau und Schnittstellen

- **EnchantmentRules** verwaltet die einmaligen Werkstücke, die Wahl und das Wiedersehen. **EnchantmentView** zeigt die Varianten. **SpellArt** zeichnet die Effekte und erzeugt auf Wunsch die Tonfolgen. **FernStory** prüft die Voraussetzungen und ergänzt über **JournalRules** die Erinnerungen an die Kinderbank.
- **YearEvents** verwaltet die Termine, Projekte und Abschlüsse je Welt. **YearView** zeigt Vorschau und Entscheidungen. **ArchiveStory** ermittelt, welche Seiten beim Tagesabschluss hinzukommen. Die Beziehung ändert sich erst nach dem Verkauf.
- **RestorationRules** bestimmt Josts Termine, Art, Zustand und Preis mit voneinander getrennten Zufallsziehungen. **RestorationStories** enthält die beiden Materialwege und die späteren Reaktionen. **RestorationView** verbindet Werkbank und Marktbesuch mit den Aktionen der GameSession. **BenchArt** zeichnet das Werkzeug und die Partikel über das Werkstück. Animationen blockieren keine Eingaben.

- **App** verwaltet die Ansichten, Bestätigungen und die laufende GameSession. Ansichten erhalten eine Kopie des Zustands und senden Benutzerwünsche als Signale; sie ändern keine Bestände direkt.
- **GameSession** beginnt neue Partien in `LETTER`. Normale Tage durchlaufen `WORLD_SELECTION → CITY_MAP → VISIT → EVENT → SUMMARY`. Die erste Abrechnung öffnet `SETTLEMENT`. Ein bezahlter Laden kann zur Entscheidung wieder aufgerufen werden. `resume_journey` führt zur Weltwahl. `stay_here` beendet die Partie mit Teilerfolg. Alle Enden führen zu `GAME_OVER`. `changed` aktualisiert die Ansicht, `save_failed` öffnet den Fehlerdialog.
- **GameState** speichert Geld als ganze Cent und Pfennig sowie die nächsten Welttage. `last_summary` enthält den letzten Handelstag vor einer etwaigen Abrechnung. `ending()` leitet den Endtyp aus Weltchaos und beiden Ergebnissen ab. Ein offener Termin ist keine Niederlage. Das Chaosende hat Vorrang.
- **InheritanceRules** erzeugt die geerbten Waren und speichert Forderungen, Briefstatus und Zahlungsergebnisse. Die Prüfung an Tag 366 arbeitet auf einer Zustandskopie. Brief, Abrechnung und freiwilliger Teilerfolg werden jeweils vor dem Ansichtswechsel gespeichert. Ein Fehler lässt den Ausgangszustand unverändert.
- **SaveService** wählt mit `select_slot` den Platz und liefert mit `slot_summaries` die drei Karten im Hauptmenü. Lesen, Schreiben und Wiederherstellen betreffen die aktuelle Hauptdatei und deren Sicherung. `committed` meldet das erfolgreiche Ersetzen der Hauptdatei. Das Speicherverzeichnis ist für Tests austauschbar. **SaveTransfer** übernimmt Dateiauswahl, Größenprüfung und Export. **App** zeigt vor dem Import den Zielplatz und die Vorschau zur Bestätigung.
- **JournalRules** ermittelt passende Auslagenplätze, prüft Antworten und ordnet abgeschlossene Besuche den Erinnerungen zu. `GameSession.answer_story` verwendet bei einer Rücknahme die reguläre Aktion `withdraw`. `JournalRules.close_day` arbeitet auf dem vorbereiteten Folgezustand unmittelbar vor dem Hinzufügen der Tagesbuchung. So verweisen neue Seiten auf genau diesen Besuch.
- **JournalRules.lantern_task** ermittelt den Baufortschritt aus den Seiten der Messingschwalbe. `GameSession.lantern_step` prüft den Ort und die Materialien vor dem Verbrauch. Ein begonnener Schritt liegt bis zum Abschluss in `journal._step`. Über die drei Seiten `clockwork`, `starlight` und `lantern` lässt sich der Fortschritt nach dem Laden wiederherstellen.
- **JournalAnalysis** gruppiert analysierte Angebote nach Rezept, sortierten Material-IDs und gespeicherter Qualität. Auch verkaufte Exemplare bleiben anhand ihrer Buchungen nachvollziehbar. **JournalView** zeigt Einträge, Warenanalyse und Begegnungen. Die Schrift `Kalam-Regular.ttf` liegt im Spielprojekt.
- **Seasons** leitet aus jedem Welttag die Jahreszeit im 365-Tage-Zyklus ab. **CityMap** setzt bedienbare Gebäude über die acht Stadtbilder. Unruhe färbt die Karte ein und verändert die Lichtpartikel. Visuelle Effekte ändern den Ereigniszufall nicht.
- **WorkshopView** und **FurnitureArt** verwenden dieselben Rezept- und Materialdaten für die drei Auslagenplätze, das Lager und die Vorschau. **ShopEffect** zeichnet Hammer und Münzen. **MerchantPortrait** liest sechs Motive aus einem gemeinsamen Bild.
- **LedgerRules** erzeugt, validiert und summiert Tagesbuchungen. **LedgerView** und **LedgerChart** zeigen Verlauf, Produkte und Buchungen an. Der direkte Ladenbesuch nutzt `choose_world(id, true)` einschließlich der regulären Preisberechnung.
- **RegularCustomers** verwaltet je Welt drei Bekanntschaften und eine mögliche Bitte. **CustomerView** zeigt Porträts, Auswahl und Liefermöglichkeit. **GameSession** verarbeitet `answer_regular` und `deliver_regular`.
- **RivalRules** liest die jüngsten Verkäufe aus dem Geschäftsbuch, berechnet lokale Rabatte und bestimmt Bitten um Holz. `develop` startet am Rabatttag den Nachbau des erfolgreichen Modells. `adjust` ersetzt bei Verkaufsbeginn das Modell innerhalb derselben Kategorie und Preisklasse. **RivalView** zeigt Vorschau und Termin. **GameSession** prüft `talk_rival` und `answer_rival`.
- **ChanceRules** ermittelt die fünf freiwilligen Begegnungen aus Startwert, Welt, örtlichem Tag und laufendem Entwurf. **ChanceView** zeigt die Auswahl im Reiter Konkurrenz. `GameSession.answer_chance` übernimmt die Entscheidung und erfasst Restpostenkäufe. `ChanceRules.close_day` aktualisiert die Entwürfe und liefert die Antwort für den Tagesbericht. **LedgerRules** zählt bezahlte Holzlieferungen zum Rohstoffverkauf und Restposten zu den Einkäufen.
- **FestivalRules** bestimmt Termine, Themen, Teilnahme, Rang und Bauplan. `GameSession.festival_entry` prüft den Marktbesuch, `festival_trophy` den Ladenbesuch. **FestivalView** und **KeepsakeArt** zeigen die Jurywertung und die Andenken. Wettbewerbe speichern die Merkmale des ausgestellten Möbels. Es kann später verkauft werden, ohne dass der Eintrag verloren geht.
- **TradeRules.value** liefert ohne Spielzustand den Anfangswert. Mit Spielzustand berücksichtigt die Funktion die örtliche Gewöhnung. **MarketRules** und **WeeklyMarket** verwenden für die Preisbewertung den Stand vor der heutigen Gewöhnung.
- **TownEvents** ermittelt örtliche Ereignisse aus Partiezufall, Welt, Jahreszeit und Tag. Die Session wendet örtliche Aufschläge bei der Weltwahl an und entfernt sie vor dem Speichern am Abend. Im Laden wird die Nachfrage nach dem Chaosereignis, vor Tageslimit und Finanzierung angepasst. **CustomerReactions** ergänzt den Tagesbericht um eine passende Rückmeldung.
- **TradeView** stellt Händler, Bibliothek und Ladenregister dar. Auswahl, Preiseingaben, Listenposition und Fokus bleiben bei Besuchsaktionen erhalten. Benutzerwünsche gehen über App an die validierten Session-Aktionen `buy_material`, `sell_material`, `learn`, `buy_recipe`, `craft`, `analyze`, `exhibit`, `withdraw` und `set_price`. Fehler werden über `action_failed` angezeigt.
- **MarketCalendar** zeigt beide Wochenfolgen, Festtermine und die lokalen Lieferfristen. **WeeklyView** ergänzt `TradeView` um Marktgasse, Stand, Stadtfest und Auftrag. Die Abgabe im eigenen Laden und am Markt verwendet dieselbe Prüfung.
- **WeeklyMarket** leitet die drei Händler aus `event_seed`, Welt und lokaler Woche ab. Ein eigener Zufallsgenerator zieht ohne Zurücklegen. Angebot, Bestand und Kundenwunsch bleiben beim erneuten Öffnen desselben Tages reproduzierbar. Je nach Kunde gelten Einzelstücke, Stühle oder Tische und Truhen als bevorzugt. Die Zahlungsgrenze je Standplatz beträgt höchstens 240 € bzw. 200 S.
- **GameSession** prüft `visit("weekly")` separat. Die fünf dauerhaft zugänglichen Orte in `GameState.LOCATIONS` bleiben unverändert. `buy_weekly`, `rent_stall`, `stall_exhibit`, `stall_withdraw` und `stall_price` gelten nur beim Marktbesuch. `answer_order` verarbeitet `accept`, `negotiate` und `decline`. `deliver_order` verlangt ein passendes Lagerstück in der richtigen Welt innerhalb der Frist.
- **GameCatalog** trennt die acht exotischen Materialien in `EXOTIC_ROWS` von den regulären Rohstoffen und ihrer wöchentlichen Preisliste. Die Händlerkennung `market` bezeichnet die Bezugsquelle der Exoten. `GameCatalog.amount` bestimmt die Posten je Materialgruppe, standardmäßig einen. `min_skill` begrenzt den Bau des Schreibtischs. **TradeRules** erkennt Einzelstücke an den Material-IDs. **MarketRules** berechnet ihre Ladennachfrage separat, damit ein Einzelangebot die Nachfrage nach Serienmöbeln nicht erhöht.

**Migration älterer Chaoswerte.** Für Formate 1 bis 4 gelten weiterhin die Umrechnungen aus Version 0.6.0. Bestände, Auslagen, Qualität und historische Berichte bleiben erhalten. Weltchaos wird auf 100 begrenzt; Gewöhnung wird proportional auf die neue Materialskala übertragen, angebrochene Gewöhnungsfolgen bleiben erhalten. Erholung beginnt bei 0. Vor Format 3 beginnen Chaos und Gewöhnung bei 0, vor Format 4 das Händleransehen bei 100 ohne Verstöße. Erst erfolgreiches Speichern ersetzt die alte Datei und sichert ihr Original.

**ChaosRules** kapselt Materialrisiken, Warenart-Schlüssel, gedeckelte Auslagensumme, Wachstum, Erholung, Gewöhnung, Zufallsereignisse und Nachfragewirkung. **MerchantDialogue** erzeugt ausschließlich lesende, zustandsabhängige Gesprächshinweise. `end_round` bereitet den Folgezustand mit Tagesbericht und Buchung einmalig vor. Bei `can_combine_event()` ruft die App `finish_event` automatisch auf. Schlägt das Speichern fehl, bleibt derselbe vorbereitete Tag zur Wiederholung erreichbar.

**ReputationRules** erkennt Dumping bei einem Ladenbesuch, wenn ein Angebot mindestens 20 % unter dem örtlichen Produktwert oder unter den lokalen Vergleichskosten liegt. Die Vergleichsrechnung nutzt reguläre Wochenpreise und für Exoten den Basispreis des örtlichen Gegenstücks. Aufschläge betreffen nur benötigte reguläre Rohstoffe der Welt. Nach drei fairen Ladenöffnungen mit belegter Auslage steigt das Ansehen um bis zu einen Punkt und jede Materialwarnung sinkt um eine Stufe. Andere Besuche und leere Auslagen pausieren die Zählung. Dumping und verpasste Lieferfristen für Marktaufträge setzen sie auf null. Die Preise werden bei `choose_world` neu veröffentlicht. Weitere Einzelheiten stehen unter [Reputation und Gespräche](reputation-und-gespraeche.md).

### Speicherformat 16

| Feld | Inhalt |
| --- | --- |
| `format_version` | Ganzzahl 16. Jeder Speicherplatz enthält eine vollständige Partie. Die Platznummer gehört zur Dateiauswahl. |
| `magic.jobs` | Je übergebenem Werkstück die örtliche Tagesnummer `day`, Variante `choice` (0 oder 1) und Tag des Wiedersehens `followup` (bis dahin 0). Einträge und Wiedersehen müssen zu den Ladenbesuchen im Geschäftsbuch passen. |
| `magic.fern` | Anfangs leer. Nach der Antwort steht `choice` für den Ruf nach Oma oder den Gruß an den Gast. Die Buchseiten halten die Reihenfolge der Besuche fest. |
| `year.real`, `year.fantasy` | Je Projekt örtlicher Beginn `start`, Wahl `path`, Abschlusstag `finish` und Hilfe `help`. Bis zum Abschluss stehen die letzten beiden Werte auf 0 und leerem Text. |
| `last_summary.highlight` | Am Projektbeginn oder Abschluss enthält der Bericht die Projektkennung und die Phase. Beide Termine müssen zur Veranstaltungswoche und zum Geschäftsbuch passen. |
| `journal.pages` | Jede freigeschaltete Seiten-ID verweist auf den nullbasierten Index eines abgeschlossenen Besuchs in `ledger.entries`. Mehrere Seiten können auf denselben Besuch verweisen. Die Schlussseite ergibt sich aus der Abrechnung und den Erinnerungen. |
| `journal.stories` | Pro Welt leer oder mit örtlichem `day`, Antwort `choice` aus `show`, `evade` oder `withdraw` und `followup` für den späteren Ladenbesuch. Die 0 steht für ein ausstehendes Wiedersehen. |
| `inheritance` | Im freien Spiel leer. Sonst `difficulty` mit `easy`, `normal`, `hard` oder `impossible`, `amounts` in Cent bzw. Pfennig, `letter_read` und je Welt ein Eintrag in `results` mit `open`, `paid`, `lost` oder `abandoned`. |
| `ledger` | `migrated` kennzeichnet übernommene Partien ohne frühere Buchungen. Jede Zeile in `entries` enthält Welt, Welttag, Ort, Ladenumsatz, Rohstoffverkauf, Materialeinkauf, Rezeptkauf und die beiden Herstellungskosten in Cent und Pfennig. Bei Marktbesuchen und Auftragslieferungen folgen drei weitere Beträge für Standmiete, Standumsatz und Auftragszahlungen. |
| Angebote in `ledger.entries` | Bei Ladenbesuchen und gemieteten Ständen enthält das letzte Feld bis zu drei Angebote aus Warenart, Stückpreis und verkaufter Menge. Bei analysierten Angeboten kommen ab Format 11 Qualität und damaliger örtlicher Wert vor der Gewöhnung dieses Tages hinzu. Die Menge 0 erfasst ein erfolgloses Angebot. Zeilen vor Format 9 enthalten keine Angebotsliste. |
| `money` | `eur_cent` und `fantasy_pfennig` als nichtnegative Ganzzahlen |
| `event_seed` | Gespeicherter Partiezufall für reproduzierbare Tagesereignisse und Markthändler |
| `inventory` | `materials` ordnet jeder Material-ID eine positive Anzahl zu. `prototype_ids` enthält eindeutige Exemplar-IDs. |
| `prototypes` | Je Exemplar-ID die Felder `recipe_id`, `material_ids`, gespeicherte `quality`, `created_order` und `analyzed` |
| `next_prototype_id` | Fortlaufender Zähler für eindeutige IDs und die feste Erstellreihenfolge |
| `skills`, `recipes` | Gemeinsame Fähigkeitswerte, darunter `communication`, `repair` und `enchant` mit jeweils 0 oder 1, und eindeutige bekannte Rezept-IDs |
| `restoration.jobs` | Auftrag mit `route` −1 nach Untersuchung oder 0 und 1 für die Materialwahl. Mit Abschluss verweist der Eintrag in Omas Buch auf den Reparaturtag. |
| `restoration.finds` | Herkunft und Kauftag bestimmen das Angebot. Route −2 bezeichnet ununtersuchte Funde. Reparatur und Verkauf haben jeweils Welt und Welttag. Die Prüfung gleicht den zeitlichen Ablauf anhand der Buchungsfolge über beide Welten ab. |
| `restoration.decor` | Zwei Plätze pro Welt mit leerem Text oder der Kennung eines restaurierten, unverkauften Stücks. |
| `spirits` | Je Gast Bindung sowie besuchte Gesprächstage und Antworten. Die zusätzliche Buchseite `first_visitor` ist mit Lumis Gespräch und dem abgeschlossenen Ladenbesuch verknüpft. |
| `worlds.fantasy.custom` | Je Auftrag Start, Frist, Preis in Pfennig und bei Übergabe auch Tag, Variante und Qualität. `custom_delivery` zählt als Auftragseinnahme im Geschäftsbuch. |
| `worlds` | Genau `real` und `fantasy`. Jede Welt enthält `day` ab 1, `display`, `price_week`, aktuelle `prices`, `chaos` (0 bis 100), `recovery_days` (0 bis 2), `familiarity`, `reputation`, `dumping_materials`, `fair_days`, `order`, `regulars`, `rivals`, `chance` und `festival`. |
| `familiarity` | Rezept plus sortierte Material-IDs bestimmen die Warenart mit dauerhafter `reduction` und unvollständiger `streak` (0 bis 2). |
| `reputation`, `dumping_materials`, `fair_days` | Örtliches Händleransehen (0 bis 100), erfasste Dumpingtage je Material (1 bis 6) und bisherige faire Öffnungstage (0 bis 2) |
| `order` | Leer oder ein lokaler Auftrag mit `recipe_id`, `material_id`, `start`, `due`, `advance` und `total`. Die Frist enthält den letzten zulässigen Liefertag. |
| `rivals` | Je zwei Einträge in `relations` und `talked` für das Verhältnis und den letzten Gesprächstermin. Die heutige Antwort in `choice` wird vor dem Speichern geleert. |
| `chance` | `study` enthält den laufenden Entwurf, `models` je Werkstatt das jüngste fertige Modell. Die Entwürfe enthalten `start`, `recipe_id` und `choice`. In `memories` stehen je Person Tag, Anlass und Antwort der letzten Begegnung. |
| `festival` | `entries` verwendet den örtlichen Festtag als Schlüssel. Jeder Eintrag enthält den Index `visit` im Geschäftsbuch, Rezept, Material-IDs, Qualität, Platzierung und gegebenenfalls den gewonnenen Bauplan. `display` verweist auf den aufgestellten Pokal oder ist leer. |
| `last_summary.chance` | Nur bei einer Antwort. Anlass, Person, Wahl, Kosten und Reaktion müssen zu Datum und gespeicherter Erinnerung passen. Ein Restpostenkauf hat genau eine Buchung mit `kind = chance_purchase`. |
| `last_summary.spirit`, `last_summary.custom` | Gespräche mit den neuen Gästen und heutige Auftragsereignisse. Lieferungen erscheinen auch in den Buchungen. |
| `last_summary.rival` | Bei einer Antwort werden Person, Material, Menge, Betrag, Entscheidung und Reaktion gesichert. Eine Lieferung hat genau eine Buchung mit `kind = rival_supply`. |
| `regulars` | Vertrauen und Kapitel je Person in `trust` und `chapters`, die persönliche Bestellung in `order` und der nach dem Tagesabschluss geleerte Gesprächsstatus `last`. |
| `display` | Drei feste Einträge je Welt. Leere Plätze enthalten `null`, belegte `prototype_id` und `price_minor` in örtlicher Währung. |
| `last_summary` | Anfangs leer. Später enthält der Bericht Welt, Ort, Tag, `start_money`, `end_money`, `transactions`, `sales`, `costs`, `income`, `event_id`, interne `chaos`-Diagnose und `dumping`. Einzelstücke tragen in `sales` das Merkmal `unique`. Historische Berichte bleiben lesbar. |
| `last_summary.weekly` | Bei einem Marktbesuch, einer Lieferung oder einem Fristablauf enthält der Bericht `rented`, `customer`, `choice`, `results`, `delivered` und `expired`. Die abgeschlossene Lieferung enthält zusätzlich die Restzahlung `payment`. |
| `last_summary.regular`, `last_summary.town`, `last_summary.reaction` | Je nach Tagesverlauf enthalten sie das Ergebnis einer persönlichen Bitte, das örtliche Ereignis mit betroffenem Platz und die Kundenreaktion. Das Merkmal `seasonal` kennzeichnet die Auswahl aus den neuen saisonalen Ereignislisten. |

Während des Marktbesuchs liegen gekaufte Mengen, Standplätze und die Entscheidung im vorläufigen `state.data.weekly`. Das Einsetzen am Stand nimmt ein Exemplar vorübergehend aus der Lagerliste. Beim Abschluss entfernt die Session verkaufte Stücke, legt die übrigen zurück und verwirft den temporären Bereich. Ein Spielstand mit laufendem Marktbesuch wird abgewiesen.

Der Tagesbericht führt `weekly_purchase`, `chance_purchase` und `stall_rent` als Ausgaben sowie `stall_sale`, `order_advance`, `order_delivery`, `regular_delivery` und `rival_supply` als Einnahmen in `transactions`. Das Geschäftsbuch zählt Markteinkäufe und Restposten zu den Materialeinkäufen. Vorschuss und Restzahlung gehören jeweils zum tatsächlichen Zahlungstag. Standverkäufe werden getrennt von Ladenumsätzen geführt.

Die Validierung prüft Pflichtfelder, IDs, Wertebereiche, Preislisten, Handelsbericht, Erstellreihenfolge und Eigentum. Jedes gespeicherte Exemplar liegt entweder im Lager oder auf genau einem Auslagenplatz. Die Prüfung umfasst auch Auftragspreise und -fristen sowie die Übereinstimmung von Marktbuchungen, Zahlungseingängen und Tagesbilanz. Erinnerungen müssen zum jeweiligen Ort und Wiedersehen zum nächsten Ladenbesuch derselben Welt passen. Ganzzahlige JSON-Zahlen werden beim Laden in Integer überführt. Ältere gebrochene Qualitätswerte bleiben erhalten. Für Geldbestände gilt eine technische Obergrenze von 10¹² Cent bzw. Pfennig. Zu den Orts-IDs `shop`, `smith`, `sawmill`, `tailor` und `library` kommt an Markttagen `weekly` hinzu.

Git führt Quellen, Ressourcen, UID-Dateien, Dokumentation und Werkzeuge. `.tools/`, `game/.godot/`, `build/` und `tmp/` sind ausgeschlossen. Das öffentliche Repository ist [OnekoSL/ein-shop-zwei-welten](https://github.com/OnekoSL/ein-shop-zwei-welten); `main` folgt `origin/main`.

## Prüfungen wiederholen

Alle Befehle im Projektstamm in PowerShell 7 ausführen. Beim ersten Durchlauf oder nach dem Hinzufügen neuer Skripte und Bilder das Projekt importieren. Die folgenden Tests verwenden eigene Speicherverzeichnisse.

```powershell
$engine = (Resolve-Path .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe).Path
$out = Join-Path (Get-Location) 'build\qa\version-0180'
& $engine --headless --path .\game --editor --import
if ($LASTEXITCODE -ne 0) { throw 'Projektimport fehlgeschlagen' }
```

Die Wochenmarktprüfung lässt sich anschließend einzeln aufrufen.

```powershell
$scriptFile = (Resolve-Path .\tools\qa_weekly.gd).Path
& $engine --headless --path .\game --script $scriptFile -- (Join-Path $out 'weekly')
if ($LASTEXITCODE -ne 0) { throw 'Wochenmarktprüfung fehlgeschlagen' }
```

[qa_weekly.gd](../tools/qa_weekly.gd) prüft in beiden Welten Händlerauswahl, Warenbestand, Standmiete, Preisgrenzen, ausbleibende Verkäufe, Aufträge und Fristen. Die Prüfung umfasst auch einen fehlgeschlagenen Speicherversuch, einen erneuten Abschluss und die Migration aus Format 7 direkt vor der Abrechnung. [qa_exotics.gd](../tools/qa_exotics.gd) prüft die acht Exoten, Einzelstückverkäufe, Risiko und die Erholung des Händleransehens.

Für die vollständige Godot-Prüfung nach dem Import die folgende Schleife verwenden. Geschäftsbuch, Möbel, exotische Materialien und Oberfläche laufen mit dem Renderer. Die übrigen Tests benötigen kein Fenster.

```powershell
foreach ($name in 'state','slots','trade','reputation','chaos','game_over','inheritance','merchants','weekly','exotics','regulars','reactions','town','seasons','rivals','chance','festivals','values','journal','spirits','custom_orders','stories','finds','year','archive','fern','enchant','balance','ledger','furniture','ui') {
    $scriptFile = (Resolve-Path ".\tools\qa_$name.gd").Path
    $mode = if ($name -in 'ledger','furniture','ui','exotics') { '--disable-vsync' } else { '--headless' }
    & $engine $mode --audio-driver Dummy --path .\game --script $scriptFile -- (Join-Path $out $name)
    if ($LASTEXITCODE -ne 0) { throw "Prüfung fehlgeschlagen bei $name" }
}
$test = (Resolve-Path .\tools\qa_balance.gd).Path
& $engine --headless --path .\game --script $test -- (Join-Path $out 'sensitivity') --sensitivity
if ($LASTEXITCODE -ne 0) { throw 'Balanceprüfung mit abweichenden Standpreisen fehlgeschlagen' }
& $engine --headless --path .\game --script $test -- (Join-Path $out 'decisions') --rivals
if ($LASTEXITCODE -ne 0) { throw 'Balanceprüfung mit Entscheidungen fehlgeschlagen' }
& $engine --headless --path .\game --script $test -- (Join-Path $out 'stories') --stories
if ($LASTEXITCODE -ne 0) { throw 'Balanceprüfung mit Oskar und Yuna fehlgeschlagen' }
& $engine --headless --path .\game --script $test -- (Join-Path $out 'impossible') --impossible
if ($LASTEXITCODE -ne 0) { throw 'Balanceprüfung auf Unmöglich fehlgeschlagen' }
& $engine --headless --path .\game --script $test -- (Join-Path $out 'fair-campaigns') --festivals
if ($LASTEXITCODE -ne 0) { throw 'Balanceprüfung mit allen Stadtfesten fehlgeschlagen' }
& $engine --headless --path .\game --script $test -- (Join-Path $out 'custom') --custom
if ($LASTEXITCODE -ne 0) { throw 'Balanceprüfung mit Maßanfertigungen fehlgeschlagen' }
& $engine --headless --path .\game --script $test -- (Join-Path $out 'repairs') --repairs
if ($LASTEXITCODE -ne 0) { throw 'Balanceprüfung mit Restaurierungen fehlgeschlagen' }
& $engine --headless --path .\game --script $test -- (Join-Path $out 'year-campaigns') --year
if ($LASTEXITCODE -ne 0) { throw 'Balanceprüfung mit Jahresereignissen fehlgeschlagen' }
& $engine --headless --path .\game --script $test -- (Join-Path $out 'magic') --enchant
if ($LASTEXITCODE -ne 0) { throw 'Balanceprüfung mit Verzauberung fehlgeschlagen' }
```

`report.json` liegt je nach Test im jeweiligen Ausgabeordner oder dessen Laufunterordner. Der Zustandstest blockiert absichtlich einen Verzeichnispfad. Die Godot-Meldung `Could not create directory` für genau diesen Fall ist erwartet. Exitcode, Prüfbericht und Protokoll kontrollieren. Die Oberflächenprüfung verwendet Maus- und Tastaturereignisse im Viewport. Die PNGs zusätzlich bei Mindestgröße 960 × 540, Startgröße 1280 × 720 und maximiertem Fenster auf abgeschnittene Texte, erreichbare Aktionen und Fokus prüfen.

[qa_journal.gd](../tools/qa_journal.gd) prüft beide Begegnungen, die Rückkehr nach erneutem Laden, mehrere gleichzeitig gefundene Seiten, Speicherfehler, die Übernahme aus Format 10 und ungültige Verweise. Für eine kürzere Oberflächenprüfung rund um das Werkstattbuch und die Importvorschau genügt nach dem Projektimport der folgende Aufruf.

```powershell
$test = (Resolve-Path .\tools\qa_ui.gd).Path
& $engine --disable-vsync --path .\game --script $test -- (Join-Path $out 'book-only') --book-only
if ($LASTEXITCODE -ne 0) { throw 'Oberflächenprüfung des Werkstattbuchs fehlgeschlagen' }
```

### Gezielte Prüfungen für 0.18.0

[qa_enchant.gd](../tools/qa_enchant.gd) spielt beide Varianten aller Aufträge durch und vergleicht dieselben Verkäufe ohne Zauber. Es prüft die Übernahme aus Format 15, widersprüchliche Einträge, Speicherfehler und die Sicherung. [qa_fern.gd](../tools/qa_fern.gd) prüft die Reihenfolge der Buchseiten und beide Entscheidungen vor und nach einer Türreparatur. Die [Testspielstände](werkstattbuch.md#das-silberne-farnblatt) lassen sich dort erzeugen.

Mit `--magic-only` spielt [qa_ui.gd](../tools/qa_ui.gd) nur den Weg über die Bibliothek, die vier Aufträge und das Wiedersehen. Mit `--ferns` kommen die zwei Szenen an der Kinderbank hinzu. Die Aufrufe verwenden den Godot-Editor und getrennte Testverzeichnisse.

```powershell
$test = (Resolve-Path .\tools\qa_ui.gd).Path
$inputs = @((Join-Path $out 'magic-ui'), '--magic-only')
$fern = Join-Path (Get-Location) 'build\qa\EinShopZweiWelten-0.18.0-Farnblatt.json'
$moon = Join-Path (Get-Location) 'build\qa\EinShopZweiWelten-0.18.0-Mondholz.json'
if ((Test-Path -LiteralPath $fern) -and (Test-Path -LiteralPath $moon)) { $inputs += @('--ferns', $fern, $moon) }
& $engine --disable-vsync --audio-driver Dummy --path .\game --script $test -- @inputs
if ($LASTEXITCODE -ne 0) { throw 'Oberflächenprüfung der Zauberwerkbank fehlgeschlagen' }
```

### Gezielte Prüfungen für 0.17.0

[qa_year.gd](../tools/qa_year.gd) prüft Fristen, Verkäufe und ungültige Daten. [qa_archive.gd](../tools/qa_archive.gd) prüft beide Wege und nachgeholte Kapitel. Das [Werkstattbuch](werkstattbuch.md#die-rathausmappe) beschreibt die spielbaren Fortsetzungen. Mit `--year-only` prüft [qa_ui.gd](../tools/qa_ui.gd) alle acht Vorschauen und zwei vollständige Projekte.

### Gezielte Prüfungen für 0.16.0

[qa_finds.gd](../tools/qa_finds.gd) spielt unter anderem Fehlkäufe, Dekoration, Rücknahme, mehrere gleichartige Fundstücke und Standverkäufe mit ihren Buchungen durch. [qa_stories.gd](../tools/qa_stories.gd) prüft beide Antworten und die Verknüpfungen mit dem Werkstattbuch. Für alle Varianten und das Erzeugen eines Spielstands unmittelbar vor der Türreparatur die zusätzlichen Parameter aus [Omas Werkstattbuch](werkstattbuch.md) verwenden.

```powershell
$test = (Resolve-Path .\tools\qa_ui.gd).Path
& $engine --disable-vsync --path .\game --script $test -- (Join-Path $out 'bench-ui') --repairs-only
if ($LASTEXITCODE -ne 0) { throw 'Oberflächenprüfung der Werkbank fehlgeschlagen' }
```

Der Zusatz `--door <absoluter Pfad zur Tuer.json>` nach `--repairs-only` spielt auch das dreimalige Anklopfen, die Wahl des Mondholzes und das Öffnen der illustrierten Erinnerung durch.

### Gezielte Prüfungen für 0.15.0

[qa_custom_orders.gd](../tools/qa_custom_orders.gd) erprobt Preisgrenzen, Abgaben, Fristen, gespeicherte Aufträge und abgewiesene Änderungen. [qa_spirits.gd](../tools/qa_spirits.gd) prüft den Besuchsplan, Antworten und Bindungen. Für beide Varianten des Wiedersehens mit Lumi zusätzlich eine Kopie des Laternenstands aus der Werkstattbuchprüfung verwenden. Der [Ablauf](gaeste-der-anderen-welt.md) beschreibt den zweiten Parameter.

```powershell
$test = (Resolve-Path .\tools\qa_ui.gd).Path
& $engine --disable-vsync --path .\game --script $test -- (Join-Path $out 'spirit-ui') --spirits-only
if ($LASTEXITCODE -ne 0) { throw 'Oberflächenprüfung der neuen Gäste fehlgeschlagen' }
```

Der Durchlauf prüft die Sprachlektion, eine Lieferung an Fenja, die vier Werkstätten, das Wiedersehen mit Lumi und die neue Buchseite. Die [Balancereihe](gewinnobergrenze.md) mit `--custom` ergänzt eine vollständige Partie pro Schwierigkeit mit allen vier Lieferungen.

### Gezielte Prüfungen für 0.14.0

Nach dem Import die oben gesetzten Variablen `$engine` und `$out` weiterverwenden. [qa_festivals.gd](../tools/qa_festivals.gd) prüft Festtermine, Wertung in beiden Welten und Baupläne. Für die Bedienung mit Kalender, Jury, Tagesbericht und Andenken läuft [qa_ui.gd](../tools/qa_ui.gd) mit dem Renderer.

```powershell
$test = (Resolve-Path .\tools\qa_festivals.gd).Path
& $engine --headless --path .\game --script $test -- (Join-Path $out 'festivals')
if ($LASTEXITCODE -ne 0) { throw 'Prüfung der Handwerksfeste fehlgeschlagen' }
$test = (Resolve-Path .\tools\qa_ui.gd).Path
& $engine --disable-vsync --path .\game --script $test -- (Join-Path $out 'festival-only') --festival-only
if ($LASTEXITCODE -ne 0) { throw 'Oberflächenprüfung der Handwerksfeste fehlgeschlagen' }
```

[qa_chance.gd](../tools/qa_chance.gd) prüft den Nachbau aller acht Möbel, die fünf freiwilligen Begegnungen, Abgaben, Kaufbeträge und Wiederaufnahme. [qa_slots.gd](../tools/qa_slots.gd) prüft die Trennung der drei Speicherplätze. Für diese beiden Tests genügt die obige Schleife mit `foreach ($name in 'chance','slots')`.

[qa_balance.gd](../tools/qa_balance.gd) spielt Leicht, Normal und Schwer mit und ohne Markt. Eine weitere Partie auf Schwer beschränkt die Rohstoffe auf die jeweilige Welt. Die zusätzlichen Läufe variieren Standpreise, Reaktionen auf die Konkurrenz und Antworten im Werkstattbuch. `--impossible` prüft die vierte Stufe mit mehreren Startwerten und Kontrollpartien mit weniger Öffnungstagen oder Truhen statt Bücherregalen. `--festivals` spielt auf allen vier Stufen die Wettbewerbssaison in beiden Welten und beantwortet die fünf Begegnungsarten. Die unabhängige [Rechnung zur Gewinnobergrenze](gewinnobergrenze.md) lässt sich mit Node.js ohne Zusatzpakete wiederholen.

```powershell
node .\tools\qa_fantasy_bound.cjs
if ($LASTEXITCODE -ne 0) { throw 'Prüfung der Gewinnobergrenze fehlgeschlagen' }
```

### Windows-Paket von Hand prüfen

Die Testskripte gehören zur Entwicklungsumgebung. Die exportierte EXE unterstützt `--script` nicht. Die ZIP außerhalb des Projekts entpacken, den Editor schließen und im Ordner der EXE einen separaten Speicherpfad verwenden.

```powershell
$saveDir = Join-Path $env:TEMP ("Shop-Test-" + [guid]::NewGuid().ToString('N'))
& .\EinShopZweiWelten.exe --accessibility always -- "--save-dir=$saveDir"
```

Der optionale Spielparameter `--save-dir=...` überschreibt ausschließlich das Speicherverzeichnis. Ohne ihn gilt der normale Benutzerpfad. `--accessibility always` aktiviert den Windows-Zugänglichkeitsbaum für die Bedienprüfung. Für einen Neustart nur die zweite Befehlszeile mit demselben `$saveDir` wiederholen.

1. Auf Platz 1 die oben beschriebenen ersten Verkäufe spielen. Vollständig beenden, neu starten und **Fortsetzen** wählen. Erwartet werden 44 € und 22 S, in beiden Welten Tag 3, ein leeres Materiallager und je ein ausgestellter Stuhl.
2. In unserer Welt den Laden an Tag 3 und 4 erneut öffnen. An Tag 5 im Sägewerk einen Posten Eichenholz und an Tag 6 beim Schmied einen Posten Eisennägel kaufen. Der Kalender sollte jetzt den Wochenmarkt unserer Welt anzeigen. Die Fantasywelt bleibt bei Tag 3.
3. **Wochenmarkt → Betreten** wählen. Händler und Bestände notieren, einen Posten kaufen und über das Hauptmenü den begonnenen Tag verwerfen. Nach **Fortsetzen** denselben Markt erneut öffnen. Händler, Bestände und Geld müssen wieder dem Tagesbeginn entsprechen.
4. Über **Mein Stand** für 50 € mieten. Da im Beispiel nur das Startrezept bekannt ist, erscheint ein Auftrag für einen Küchenstuhl aus Eichenholz. **Annehmen** wählen und die Runde beenden. Im Tagesbericht 18,75 € Vorschuss, den Auftrag bis Tag 14 und die Standmiete prüfen. Der eigene Laden hat keinen Umsatz. Nach einem Neustart muss der Kalender den offenen Auftrag weiter anzeigen.
5. An Tag 8 im eigenen Laden den bestellten Küchenstuhl herstellen. Im Register **Auftrag** den Stuhl auswählen und **Aus dem Lager liefern** drücken. Nach dem Abschluss müssen die 56,25 € Restzahlung im Geschäftsbuch stehen. Der gelieferte Stuhl und der offene Auftrag sind entfernt. Der ausgestellte Kiefernstuhl kann am selben Tag regulär verkaufen.
6. Im **Werkstattbuch** die Seiten zum ersten Verkauf, zum eigenen Bau mit örtlichen Materialien und zum ersten Wochenmarktbesuch prüfen. Wiederholte Handlungen dürfen keine doppelten Einträge erzeugen.
7. Im Hauptmenü **Exportieren** wählen und die JSON-Datei außerhalb von `$saveDir` ablegen. Einen weiteren Tag abschließen und die exportierte Datei über **Spielstand importieren** auswählen. Zuerst abbrechen und den neueren Stand prüfen. Danach den Import bestätigen. Die Tageszähler und Erinnerungen müssen wieder zur Kopie passen. Die frühere Hauptdatei mit dem zusätzlichen Tag muss jetzt als `savegame.json.bak` vorliegen.
8. Die Kopie auf Platz 2 importieren, einen weiteren Tag abschließen und über **Sicherung laden** die Kopie zurückholen. Beide Fassungen müssen auf Platz 2 erhalten bleiben. Auf Platz 3 eine Partie auf **Unmöglich** beginnen und neu starten. Platz 3 muss ausgewählt sein. Die Tageszähler der ersten beiden Plätze bleiben unverändert.
9. Auf Platz 1 bis zum ersten Fest an Tag 28 unserer Welt spielen. Vorher ein eigenes Möbel im Lager lassen. Unter **Stadtfest** einmal einreichen und das Juryergebnis prüfen. Nach dem Abschluss neu laden. Unter **Andenken** müssen Ergebnis und gegebenenfalls Pokal weiterhin verfügbar sein.

Die Browserprüfungen sind in [Web-Beta](web-beta.md) beschrieben.

## Änderung und Prüfung 0.18.0

Am 21. Dezember 2026 bestanden 16.811 Einzelprüfungen in 30 Godot-Prüfreihen, darunter 11.521 zur Oberfläche. Die zehn [Balancereihen](gewinnobergrenze.md#welcher-lerntag-lohnt-sich-für-verzauberung) ergänzen 3.097 Prüfungen in 158 Partien mit 115.340 Tageszügen. Die 145 bisherigen Partien blieben unverändert. Eine frisch aus dem Git-Index erzeugte Projektkopie bestand erneut die Tests für Zauberaufträge, Farnblatt, Jahresereignisse und die 13 neuen Vergleichspartien.

Beim ersten Durchlauf fehlte dem Test für die Speicherfunktion die neue Fähigkeit im künstlichen Testspielstand. Der Test übernimmt jetzt die vollständige Liste des Spiels. Die erste große Oberflächenprüfung brach beim Erstellen einer Bildschirmaufnahme unter Speicherknappheit ab. Beide Prüfungen liefen anschließend vollständig und fehlerfrei durch. Der absichtlich blockierte Schreibpfad bleibt Teil der Prüfung.

Ein einzelner Godot-Prozess lud 311 Dateien mit unveränderten Kassenständen. Darunter waren 191 Testspielstände aus der Prüfung von 0.17.0, zehn [Spielstände zum Ausprobieren](verzauberung.md#spielstände-zum-ausprobieren) und 110 Browserexporte. Ab Format 15 wurden alle Felder mit dem erwarteten Inhalt nach der Übernahme verglichen. Chrome und Edge exportierten nach der Zauberwoche mit drei übergebenen Einzelstücken bytegleiche Spielstände. Die [Browserprüfung](web-beta.md#lokale-prüfung-von-0180) umfasst auch den Wechsel von 0.17.0 auf 0.18.0.

Die automatischen Spieltests liefen mit dem Godot-Editor. Die exportierte Windows-EXE wurde ausschließlich als Datei geprüft. Ihr Codebereich stimmt mit der offiziellen Godot-Vorlage überein. Gegenüber 0.17.0 ändern sich nur vier Bytes der Versionsangaben. Die Windows- und Webpakete enthalten dieselben 61 kompilierten Spielskripte. Alle sieben Windows-Dateien und 90 Webdateien stimmten mit den Exportordnern überein, beide ZIPs mit ihren SHA-256-Prüfsummen.

## Änderung und Prüfung 0.17.0

Am 20. Dezember 2026 bestanden 15.962 Einzelprüfungen in 28 Godot-Prüfreihen, darunter 10.890 zur Oberfläche. Die neun [Balancereihen](gewinnobergrenze.md#was-kosten-die-acht-jahresereignisse) mit 145 Partien und 105.850 Tageszügen ergänzen 2.806 Prüfungen. Die gesonderten [Browserprüfungen](web-beta.md) umfassten auch das Update von 0.16.0.

Die Prüfsummen beider ZIPs und die enthaltenen Dateien stimmten mit den Exportordnern überein. Der Spielstandleser übernahm 191 Kopien der Formate 5 bis 15 mit unveränderten Kassen, einschließlich eines Browserexports.

**Windows-Prüfung vom 21. Dezember 2026.** Bitdefender blockierte beim automatisierten Starttest mit vielen kurzlebigen Spielinstanzen eine entpackte Testkopie. Der anschließende vollständige Systemscan nach dem Neustart meldete keinen Fund im Spielprojekt oder in den Release-Paketen. Der genaue Auslöser des Verhaltensalarms bleibt ungeklärt.

Der Codeabschnitt der Windows-EXE stimmt mit der offiziellen Godot-Vorlage überein. Gegenüber der veröffentlichten EXE von 0.16.0 unterscheiden sich nur vier Bytes der Versionsangaben. Die separaten Spieldaten enthalten in beiden Fassungen dieselben 57 kompilierten Spielskripte. Alle Dateien in den beiden ZIPs und die SHA-256-Prüfsummen wurden nach dem Scan erneut mit den Exporten abgeglichen.

## Änderung und Prüfung 0.16.0

Am 20. Dezember 2026 bestanden **17.975 Einzelprüfungen** in 26 Godot-Prüfreihen und acht Balancereihen. Davon entfielen 10.433 auf die Oberfläche, 129 auf die Geschichten und 244 auf Fundstücke. Die zusätzliche isolierte Prüfung der Werkbank einschließlich Tür und Rückblende bestand 304 Prüfungen. Die erwartete Fehlermeldung im absichtlich blockierten Speicherverzeichnis trat auf.

Die [Balanceprüfung](gewinnobergrenze.md#was-kosten-die-restaurierungen) umfasste 136 Partien mit 99.280 Tageszügen. Die 128 Partien der Vorgängerversion ergaben unveränderte Ergebnisse. Alle acht zusätzlichen Partien endeten mit zwei bezahlten Schuldscheinen.

Beide ZIP-Pakete stimmten mit ihren Prüfsummen und den Dateien der Exportordner überein. Das Windows-Archiv enthielt sieben Dateien, das Webarchiv 69. Der Leser übernahm 174 Spielstände der Formate 5 bis 14 mit unveränderten Kassen. Die entpackte Windows-EXE startete mit diesen Kopien sowie mit leerem Speicherordner. Die Kopien blieben bytegleich. Zu den geladenen Dateien gehörte die in Chrome mit Mondholz reparierte Tür. Die [Web-Prüfungen](web-beta.md) umfassen auch das Wiederholen eines abgebrochenen Updates.

## Änderung und Prüfung 0.15.0

Am 20. Dezember 2026 bestanden **17.135 Einzelprüfungen** in 25 regulären Godot-Prüfreihen und sechs zusätzlichen Balancereihen. Davon entfielen 10.127 auf Bedienung und Darstellung, 159 auf die neuen Gäste und 32 auf Maßanfertigungen. Der Speichertest erzeugte die erwartete Fehlermeldung im absichtlich blockierten Testverzeichnis.

Die sieben [Balancereihen](gewinnobergrenze.md) mit 2.464 Prüfungen umfassten **128 vollständige Kampagnen** und 93.440 reguläre Tage. Alle vier Partien mit sämtlichen Maßanfertigungen endeten mit zwei bezahlten Schuldscheinen. Die bisherigen Kontrollpartien ergaben wieder einen Teilerfolg auf Schwer und drei Fehlschläge auf Unmöglich.

Die ZIP-Prüfsummen stimmten. Das Windows-Paket enthielt alle sieben Dateien mit der erwarteten Programmversion. Der Leser übernahm 137 Stände aus den Formaten 5 bis 13 mit unveränderten Kassen. Die entpackte EXE startete mit diesen Kopien sowie mit leerem Verzeichnis. Die Dateien blieben beim Start bytegleich. Acht weitere Exporte aus dem Browser, darunter Lumis Buchseite und ein Offline-Spielstand, ließen sich anschließend unter Windows öffnen.

Das Webarchiv enthielt alle 59 Dateien des Exports bytegleich. Der Start über das entpackte Archiv und die Auslieferung von HTML, Startskript, PCK und WebAssembly unkomprimiert, mit Brotli und mit gzip wurden überprüft. Die [Web-Dokumentation](web-beta.md) beschreibt den aktuell geprüften Geräteumfang und offene Punkte.

## Änderung und Prüfung 0.14.0

Am 20. Dezember 2026 bestanden **16.130 Einzelprüfungen** in 23 regulären Godot-Prüfreihen und fünf zusätzlichen Balancereihen. Davon entfielen 9.391 auf Bedienung und Darstellung, 143 auf die Festregeln, 162 auf das Werkstattbuch samt Laterne, 149 auf Konkurrenzmodelle und Begegnungen sowie 31 auf die drei Speicherplätze. Beim absichtlich unbeschreibbaren Pfad meldete Godot den erwarteten Fehler.

Die sechs [Balancereihen](gewinnobergrenze.md) umfassten **124 vollständige Partien** mit 90.520 Tageszügen und 2.387 Einzelprüfungen. Alle 112 bisherigen Partien behielten ihre Ergebnisse. Sechs optimierte Partien auf Unmöglich deckten beide Forderungen an Tag 364. Zwei Gegenproben auf dieser Stufe verfehlten beide Zahlungen. In vier weiteren Partien mit allen acht Wettbewerben und fünf Begegnungsarten gelang auf den drei bisherigen Stufen das gute Ende. Auf Unmöglich fehlten in diesem Versuch 4.052,64 € und 52,85 GM. Die unabhängige Rechnung prüfte 19.296.000 Preise für heimische Waren in der Fantasywelt.

Das Windows-Archiv enthielt alle sieben erwarteten Dateien und die Versionsnummer 0.14.0. Der Spielstandleser übernahm 124 Dateien der Formate 5 bis 12 mit unveränderten Kassen. Die entpackte EXE startete mit diesen 124 Kopien und einem leeren Verzeichnis fehlerfrei. Alle Kopien blieben beim Start bytegleich.

Für die [Web-Beta](web-beta.md) stimmten alle 42 Dateien des entpackten Archivs mit dem Build überein. Beide ZIP-Prüfsummen stimmten. HTML, Startskript, PCK und WebAssembly wurden lokal unkomprimiert, mit gzip und mit Brotli ausgeliefert und nach dem Entpacken byteweise geprüft. Die Browsertests liefen in Chrome, Edge, Firefox und WebKit. Ein zusätzlicher Test importierte in Chrome eine Partie an Tag 28 in Platz 2, gewann die Frühlingsmesse und exportierte den Pokal sowie den Bauplan bei unverändertem Lager. Echte Tablets, Safari und die öffentliche Website sind ungeprüft.

## Änderung und Prüfung 0.13.0

Version 0.13.0 ergänzt Omas Werkstattbuch, die gemeinsame Spielstandübertragung und den Webexport. Am 20. Dezember 2026 bestanden **14.699 Einzelprüfungen** in 20 regulären Godot-Prüfreihen und drei zusätzlichen Balancereihen. Davon entfielen 8.626 auf die Bedienung und Darstellung und 144 auf das Werkstattbuch. In drei Durchläufen mit jeweils 27 Besuchen entstanden je neun Erinnerungen. Der Speichertest erzeugte die erwartete Fehlermeldung für einen unbeschreibbaren Pfad.

Der Test der entpackten Windows-ZIP prüfte die sieben Dateien, die Versionsangaben und die SHA-256-Prüfsumme. Die EXE startete einmal ohne Spielstand und mit 59 Testdateien, darunter acht Browserexporte. Keine dieser Dateien wurde beim Start verändert.

Die vier [Balancereihen](gewinnobergrenze.md) unter `build/qa/strategies-0.13.0/` umfassen **112 vollständige Partien** mit je 730 regulären Tageszügen. Die zehn Referenzpartien bestanden 181 Prüfungen, die 60 Preisproben 1.152, die zwölf Konkurrenzvarianten 228 und die 30 Geschichtenpartien 600. Bei den Geschichten wurden je Schwierigkeitsgrad neun Antwortkombinationen und ein Durchlauf ohne Antwort verglichen. Alle 30 erreichten das gute Ende. In der Kontrollpartie auf Schwer mit ausschließlich heimischen Materialien gelang nur die Zahlung in unserer Welt.

## Änderung und Prüfung 0.12.0

Am 20. Dezember 2026 bestanden die 19 regulären Godot-Prüfreihen mit **11.975 Einzelprüfungen**, davon 8.041 zur Bedienung und Darstellung. Die neuen Reihen prüfen die beiden Jahreszeitenkalender, Rohstoffaufschläge, das Beziehungs- und Rabattsystem und 8.800 Wertepaare. Die Oberfläche wurde unter anderem beim Antworten in beiden Welten, beim Marktgespräch ohne Stand, bei der Rabattaktion am Folgetag sowie im Kalender mit zwei Lieferfristen geprüft. Der Verzeichnistest der Speicherprüfung erzeugte wie vorgesehen eine Fehlermeldung.

Der [Balancetest](gewinnobergrenze.md) umfasst zehn Referenzpartien, 60 Preisproben und zwölf zusätzliche Partien mit Marktgesprächen oder Antworten auf Holzbitten. Die beiden Zusatzreihen bestanden 1.152 bzw. 228 Einzelprüfungen. In der Kontrollpartie auf Schwer mit heimischen Rohstoffen wurde nur die Euroforderung bezahlt. Die übrigen 81 Partien erreichten mit dem neuen Handelsplan das gute Ende. Getrennte Kopien mit einzeln aktivierten Regeln und die Vergleichsläufe nach dem bisherigen Preisplan sind in der Balanceauswertung beschrieben.

Der entpackte Windows-Export startete 46-mal im Headless-Modus, einmal ohne Spielstand und 45-mal mit Testpartien der Formate 5 bis 10. Das gesonderte Laden aller 45 Partien bestätigte die Übernahme beider Geldbestände und die Gültigkeit im Format 10. Die Dateien blieben beim Programmstart unverändert. Geprüft wurden sechs Paketdateien, die SHA-256-Prüfsumme und beide Versionsfelder 0.12.0.0. Die Bedienungstests liefen mit dem Godot-Editorprogramm.

## Änderung und Prüfung 0.11.0

Sechs Stammgäste bringen persönliche Aufträge mit eigenen Lieferfristen und je drei Kapiteln. Stadtereignisse beeinflussen die Nachfrage einer Möbelgruppe. Das Geschäftsbuch vergleicht Absatz und Angebotspreise über 7 oder 28 örtliche Tage oder die gesamte aufgezeichnete Partie. Format 9 übernimmt ältere Geldbuchungen und ergänzt neue Angebote ab dem nächsten Laden- oder Standbesuch.

Am 20. Dezember 2026 bestanden **11.714 Prüfungen**. Davon entfallen 7.000 auf die Oberfläche, 171 auf das Geschäftsbuch, 153 auf Möbel, 110 auf Stammgäste, 202 auf Kundenstimmen und 80 auf Stadtgeschehen. Die übrigen Tests betreffen Spielstand (176), Handel (620), Ansehen (116), Chaos (774), Chaosende (206), Erbe (361), Händler (132), Exoten (141), Wochenmarkt (139), Referenzpartien (181) und Preisvarianten (1.152).

Die [Balanceprüfung](gewinnobergrenze.md) umfasst 70 vollständige Partien mit insgesamt 51.100 Tageszügen. Die [Stammgastprüfung](../tools/qa_regulars.gd) spielt auch alle 18 Holzwünsche und anschließende Wiedersehen. [Stadtgeschehen](../tools/qa_town.gd) und [Kundenstimmen](../tools/qa_reactions.gd) sind gesondert geprüft. Der [Bildnachweis](bildgestaltung-stammgaeste.md) beschreibt die Porträts und Figuren.

Der entpackte Windows-Export startete in 20 isolierten Prüfungen ohne Fenster. Alle sechs Dateien, die ZIP-Prüfsumme und beide Versionsfelder 0.11.0.0 stimmen. Die 19 mitgegebenen Testspielstände der Formate 5 bis 9 blieben beim Start unverändert. Der Speicherdienst lud alle 19 mit den ursprünglichen Kassenständen. Berichte, Bilder und Protokolle liegen lokal unter `build/qa/version-0110/`.

## Änderung und Prüfung 0.10.0

Die Abschlussprüfung vom 20. Dezember 2026 enthält **9.553 bestandene Prüfungen**. Davon betreffen 5.962 die Bedienung und Darstellung, 139 den Wochenmarkt, 141 die exotischen Materialien, 153 die Möbel und 107 das Geschäftsbuch. Weitere Prüfungen betreffen Spielstand (176), Handel (620), Ansehen (116), Chaos (774), Chaosende (206), Erbe (361), Händler (132), Referenzpartien (120) und abweichende Preisstrategien (546). Die erwartete Fehlermeldung im absichtlich blockierten Speicherpfad blieb auf die Fehlerprüfung beschränkt.

Die [Balanceprüfung](gewinnobergrenze.md) umfasst 37 abgeschlossene Partien mit insgesamt 27.010 Tageszügen. Die Simulation nutzt bei Zwischenständen einen Speicher im Arbeitsspeicher. Sie prüft ausgewählte echte Speichervorgänge und erneutes Laden. Die Forderungen bleiben unverändert.

Der Windows-Export wurde separat geprüft. ZIP-Prüfsumme, alle sechs entpackten Dateien und beide Versionsfelder 0.10.0.0 stimmen. Die entpackte EXE startete in zwölf isolierten Prüfungen ohne Fenster, unter anderem mit den Formaten 5 bis 7, einem offenen Auftrag und allen vier Spielenden. Kein Start veränderte eine Testdatei. Protokolle und Bilder liegen lokal unter `build/qa/version-0100/`.

Zusätzlich wurden 26 archivierte Spielstände der Prüfläufe von 0.8.0 und 0.9.0 eingelesen. Alle vorhandenen Daten einschließlich der bisherigen Buchungen blieben nach der Migration erhalten. Aufträge und Zähler für faire Handelstage waren leer beziehungsweise null.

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
    & $engine $mode --audio-driver Dummy --path .\game --script $scriptFile -- (Join-Path $out $name)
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
