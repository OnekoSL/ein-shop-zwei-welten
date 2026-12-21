# Roadmap für die Umsetzung in Godot

**Stand 20. Dezember 2026**

**Bestätigt:** Godot als Engine, zunächst ein PC-Spiel (E-046); erster Build mit Godot 4.7.2 Standard, GDScript und Windows x86_64 (E-069).  
**Stand 0.18.0.** Die Meilensteine 1 bis 6 sind spielbar. In der Fantasybibliothek kannst du Analyse, Kommunikation, Reparatur und Verzauberung lernen. Es gibt acht Möbelrezepte, Wettbewerbe auf den Handwerksfesten und vier Schwierigkeitsgrade. Neben der Windows-Fassung liegt eine lokale Web-Beta vor. Für Meilenstein 7 stehen Spielerrückmeldungen und die Abnahme auf dem vorgesehenen Webserver aus. Der [Prüfstand](entwicklung.md) beschreibt die bisherigen Tests.

Das erste Ziel ist eine spielbare Fassung, in der der Spieler in beiden Welten Materialien beschafft, Produkte herstellt, Angebote vorbereitet und die wirtschaftlichen sowie gesellschaftlichen Folgen erlebt. Dafür wird zunächst eine Tischlerei umgesetzt. Das bereits ausgearbeitete Beispiel „Stuhl = Holz + Nägel“ erlaubt es, Materialwahl, Qualität, Preis, Tagesabsatz und Chaos gemeinsam zu prüfen. Der Einstieg und die Spielenden wurden vorgezogen. Wochenmarkt und Einzelstücke sind seit 0.10.0 spielbar.

Die bestätigten Regeln aus [Entscheidungen](entscheidungen.md) gelten als Grundlage. Offene Regeln werden vor dem jeweils abhängigen Arbeitsschritt konkretisiert. Vorläufige Formeln und Testwerte bleiben als solche gekennzeichnet und werden erst nach Bestätigung als verbindliche Festlegungen übernommen.

## Neu in 0.18.0

- An der [Zauberwerkbank](verzauberung.md) bekommen vier Gäste ein persönliches Einzelstück. Jeder Zauber bietet zwei Varianten zur Vorschau.
- [Das silberne Farnblatt](werkstattbuch.md#das-silberne-farnblatt) führt die Geschichte aus der Rathausmappe weiter. Eine spät reparierte Tür ergänzt die Erinnerung.
- Die [Web-Beta](web-beta.md) bietet eine Leselichtprobe, ruhige Effekte und eine Wochenaufgabe in beiden Läden. Der [Vergleich der Lerntage](gewinnobergrenze.md#welcher-lerntag-lohnt-sich-für-verzauberung) zeigt den Spielraum auf allen vier Stufen.

## Seit 0.17.0

- [Ein besonderes Jahr](jahresereignisse.md) verteilt acht illustrierte Ereigniswochen auf die beiden Welten. Jede Entscheidung hat Folgen für die beteiligte Werkstatt und die Geschichte der Stadt.
- [Omas Rathausmappe](werkstattbuch.md#die-rathausmappe) führt von der Wiedereröffnung im Frühling bis zur Weihnachtsfeier im Kinderheim. Wer eine Woche verpasst hat, kann die Seiten nachlesen.
- Die [Web-Beta](web-beta.md) erhält einen eigenen Jahreskalender mit lokalen Terminen und Offline-Vorschauen. Die [Spielbalance](gewinnobergrenze.md) ist mit und ohne Hilfe auf allen vier Stufen geprüft.

## Seit 0.16.0

- Die [Werkbank](restaurierungen.md) verbindet die neue Reparaturmagie mit vier Erinnerungsstücken, Josts Trödelmarkt, animierten Arbeitsschritten und zwei Dekorationsplätzen pro Laden.
- [Omas Geschichte](werkstattbuch.md#die-kleine-tür-unter-der-theke) erzählt, wie sie den Weg in die andere Welt fand. Die Wahl des Holzes verändert die Erinnerung und die Schlussseite.
- Die [Web-Beta](web-beta.md) hat eine Testseite, neue Wochenaufgaben und bessere Bedienung auf kleinen Bildschirmen. Die Veröffentlichung auf onekoswork.com und der Test auf echten Geräten stehen aus.

## Seit 0.15.0

- [Kommunikation](gaeste-der-anderen-welt.md) ergänzt die Magie Analyse. Fenja, Borin, Aelira und Lumi haben jeweils zwei persönliche Gespräche mit unterschiedlichen Folgen. Nach der Reparatur der Laterne führt Lumi die Geschichte aus dem [Werkstattbuch](werkstattbuch.md) fort.
- [Maßanfertigungen](massanfertigungen.md) verbinden die persönlichen Gespräche mit freier Preiswahl, Terminen und der Qualität eines selbst gebauten Stücks. Die [Balanceprüfung](gewinnobergrenze.md) schließt alle vier Stufen ein.
- Die beiden Läden zeigen vier saisonale Innenräume, Wetter am Fenster, Lichteffekte und Besucher bei der Begutachtung der Ware.
- Die [Web-Beta](web-beta.md) ist offline nutzbar und unterstützt größere Touchgeräte. Neue Wochenziele und eine freiwillige lokale Wertung ermöglichen mehrere Versuche. Eine öffentliche Rangliste ist weiterhin offen.

## Seit 0.14.0

- Bücherregal, Schreibtisch, Himmelbett und Schaukelstuhl sind in beiden Bibliotheken erhältlich. Bei den [Handwerksfesten](handwerksfeste.md) an Welttag 28, 119, 210 und 301 kann ein selbst gebautes Möbel einen Pokal und einen noch unbekannten Bauplan gewinnen (E-127 und E-128).
- Nach den Geschichten von Oskar und Yuna lässt sich die Messingschwalbe bauen. Oskar braucht Bernstein und Edelstahlnägel für das Schlagwerk, Yuna Sternenkristall und Feenseide für das Irrlicht. Die fertige Laterne leuchtet in beiden Läden (E-129).
- Die [Konkurrenz](konkurrenz.md) entwickelt eigene Varianten erfolgreicher Modelle. Eine Hochzeit, ein Restposten, ein neugieriger Magier und ein Unwetter vor dem Fest stellen den Spieler vor weitere freiwillige Entscheidungen (E-130 und E-131).
- Auf **Unmöglich** werden 291.000 € und 3.260 Goldmark fällig. Die [Testbalance](gewinnobergrenze.md) lässt die drei bisherigen Stufen und die Abrechnung an Welttag 366 unverändert (E-132).
- Windows und Browser bieten drei lokale Speicherplätze. Format 12 übernimmt die Formate 1 bis 11. Die [Web-Beta](web-beta.md) lässt sich aus dem entpackten Paket mit `node vorschau.mjs` lokal starten. Eine freiwillige Wochenaufgabe auf Normal ermöglicht den Vergleich nach je sieben Tagen. Die Ergebnisse bleiben auf dem Gerät (E-133 und E-134).

## Seit 0.13.0

- [Omas Werkstattbuch](werkstattbuch.md) sammelt Erinnerungen an den ersten Möbelverkauf, den ersten eigenen Bau und den ersten Marktbesuch. Eine weitere Seite lässt sich mit rein heimischen Materialien entdecken.
- Oskar interessiert sich für magische Nägel an einem Stuhl, Yuna für Edelstahlnägel an einer Truhe. Die Antwort prägt das Wiedersehen im Laden. Wenn beide zurückgekehrt sind, verrät Oma, was die beiden Spuren verbindet. Die Schlussseite greift die Geschichte der Werkstätten und ihrer Gäste auf (E-120 bis E-124).
- Die Warenanalyse zeigt je Welt frühere und heutige Werte sowie den tatsächlichen Absatz, auch bei erfolglosen Angeboten. Die [Balanceprüfung](gewinnobergrenze.md) umfasst 82 bisherige und 30 zusätzliche Partien. Die Forderungen bleiben gleich.
- Die [Web-Beta](web-beta.md) bietet die deutsche Kampagne für Desktop und Notebook. Spielstände lassen sich als JSON-Datei zwischen Browser und Windows übertragen. Format 11 übernimmt die Formate 1 bis 10. Frühere Buchungen bleiben erhalten, Erinnerungen und Analysewerte werden ab dem nächsten passenden Besuch erfasst (E-125 und E-126).

## Seit 0.12.0

- [Vier konkurrierende Tischlereien](konkurrenz.md) reagieren auf erfolgreiche Produkte. Auf dem Markt kann man ins Gespräch kommen. Bei einer Bitte um Holz stehen Wochenpreis, Aufpreis und Absage zur Wahl.
- Die Analyse zeigt Veränderungen des [Importaufschlags](handel-und-waehrungen.md). Gewinn und Nachfrage können sich verändern, auch wenn der Spieler denselben Verkaufspreis beibehält.
- [Acht Stadtbilder](bildgestaltung-jahreszeiten.md) und örtliche Ereignisse folgen den beiden unabhängigen Jahreszeitenkalendern.
- Speicherformat 10 übernimmt die Formate 1 bis 9. Die [Balanceprüfung](gewinnobergrenze.md) vergleicht auch die bisherige Handelsweise mit dem neuen Plan und prüft Entscheidungen zur Konkurrenz.

## Seit 0.11.0

- Oskar, Mina, Tarek, Nela, Kuno und Yuna besuchen den Laden und den gemieteten Stand. [Persönliche Bitten](spielablauf.md#freiwilliger-besuch-von-stammgästen) mit Holzwünschen und je drei Kapiteln erzählen ihre Geschichten. Im Laden kann man die Figuren anklicken.
- Zufällige Stadtereignisse wirken unabhängig vom Chaos auf die Nachfrage. Kundenstimmen erklären einzelne Verkaufsergebnisse. Das Geschäftsbuch zeigt Stückpreise, Absatz und den verbleibenden Tagesbedarf.
- Speicherformat 9 übernimmt die Formate 1 bis 8. Die [Balanceprüfung](gewinnobergrenze.md) umfasst 70 Partien. Die Schulden bleiben gleich.

## Seit 0.10.0

- Der [Wochenmarkt](wochenmarkt.md) öffnet an jedem siebten aktiven Tag je Welt. Die Weltwahl und der Kalender kündigen den Termin an. Drei von sechs Händlern je Welt bieten begrenzte Mengen exotischer Waren an.
- Drei Standplätze, Miete im Voraus, besondere Kundschaft und Aufträge mit Vorschuss erweitern den Handel. Wer schnell liefert, kann eine höhere Vergütung aushandeln. Bei Verzug sinkt das Ansehen. Faire Preise fördern die Erholung.
- Das Geschäftsbuch erfasst auch die Markttage. Format 8 übernimmt die Formate 1 bis 7. Die [Balanceprüfung](gewinnobergrenze.md) umfasst 37 Partien und eine gesonderte Obergrenze für rein lokale Fantasywaren.

## Seit 0.9.0

- **Städte und Laden.** Die Weltwahl und die beiden Stadtkarten sind im Anime-Stil illustriert. Die Karten zeigen die Städte aus leicht isometrischer Perspektive. Im Laden sind Werkbank, Regale, die magische Tür und drei Auslagenplätze zu sehen. Holz und Stoff prägen das Aussehen der Möbel. Kurze Animationen begleiten Herstellung und Verkauf (E-099 und E-100).
- **Händler.** Alle sechs [Materialhändler](reputation-und-gespraeche.md) haben Porträts, Namen und eigene Gesprächsthemen. Ihr Umgangston spiegelt das Ansehen wider. Die Städte zeigen Anzeichen von Unruhe. Händlerstandorte und Sortiment bleiben gleich (E-101).
- **Tagesablauf.** Bei bestehender Auslage führt ein direkter Weg aus der Weltwahl in den eigenen Laden. Der Spieler beendet den Tag weiterhin selbst. An ruhigen Abenden ohne Gläubiger, Dumping oder Chaosende geht es direkt zum kompakten [Tagesbericht](spielablauf.md#bestätigter-tagesablauf) mit aufklappbaren Details (E-102 und E-103).
- **Wiedereinstieg.** Das [Geschäftsbuch](spielablauf.md#geschäftsbuch) zeigt Einnahmen, Ausgaben und Gewinnverlauf je Währung. Es weist Gläubigerzahlungen getrennt aus. Omas Brief lässt sich in Partien mit ihrem Erbe jederzeit nachlesen. Format 7 übernimmt die Formate 1 bis 6. Die Aufzeichnung beginnt mit dem nächsten Tagesabschluss (E-104 und E-105).

## Umfang der ersten spielbaren Fassung

Die bestätigten Einkaufsorte und Bibliotheksfunktionen werden mit folgenden vorgeschlagenen Testinhalten umgesetzt:

| Bestandteil | Erster Umfang |
| --- | --- |
| Spielweise | Einzelspieler; Bedienung über Stadtkarte und Menüs |
| Welten | Unsere Welt und Fantasywelt; getrennte Tageszähler, Geldbestände, Angebote und geheime Chaoswerte |
| Handwerk | Tischlerei in beiden Welten, Küchenstuhl als Startrezept, sieben weitere Rezepte in den Bibliotheken |
| Materialien | Je drei verschiedene Waren bei Schmied, Sägewerk und Schneider sind bestätigt; umgesetzt sind je Welt drei Holzarten, drei Nägelarten und drei Stoffarten gemäß Testsortiment |
| Orte | Eigener Laden, Schmied, Sägewerk, Schneider und Bibliothek. Der Wochenmarkt erscheint jeden siebten Tag. |
| Bibliothek | Werte verbessern und Rezepte kaufen; einmal lernen je Besuch zusätzlich zu Rezeptkäufen. Tischlern kostenlos +1 bis Stufe 10; Analyse einmalig in der Fantasybibliothek statt Tischlern lernen |
| Lager | Gemeinsames Lager für Materialien und gebaute Exemplare; praktisch unbegrenzter Platz |
| Verkauf | Dauerhafte Ausstellungsstücke, Preiswahl, verborgener Wert, Analyse und qualitätsabhängiges Tageslimit |
| Rückmeldung | Tagesbericht, Geschäftsbuch, Werkstattbuch mit Warenanalyse, Gespräche, sichtbare Stadtstimmung und ein Ereignis nach jeder beendeten Runde |
| Markt | Acht seltene Rohstoffe, Einzelstücke, Stand mit drei Plätzen, Aufträge mit Frist und vier Handwerksfeste pro Welt und Jahr |
| Ziele | Omas Erbe und Brief, vier Schwierigkeitsgrade, Gläubigerbesuche an Welttag 1 und 366, vier Endtypen |
| Spielstand | Drei lokale Plätze mit eigener Sicherung und Dateiübertragung zwischen Windows und Browser |

Für die erste Prüfung genügt eine Folge von ungefähr 20 bis 30 Tagesrunden mit mehreren Weltwechseln. Die Schuldenfristen bleiben bei Tag 366; vorbereitete Testspielstände erlauben das Prüfen der Enden ohne hunderte manuelle Runden. Eine vollständige Partie gehört zur anschließenden Prüfung der Wirtschaft.

Weitere Handwerke, Startberufe, freie Fähigkeitsauswahl sowie eine Fortsetzung nach dem guten Ende bleiben offen. Die acht genannten Handwerksbereiche bilden die Grundlage für die spätere Auswahl und Ausarbeitung.

## Meilensteine und Abhängigkeiten

| Meilenstein | Ergebnis | Voraussetzung |
| --- | --- | --- |
| 0 | Regeln und Umfang für den ersten Handelsablauf | Bestehendes Konzept |
| 1 | Startbares Godot-Projekt und erster PC-Testbuild | Engine, Zielsystem und Oberfläche festgelegt; vollständige Wirtschaftsformeln werden erst für den Handel benötigt |
| 2 | Tagesablauf, zwei Welten und gespeicherter Grundzustand | Meilenstein 1 |
| 3 | Beschaffung, Lernen, Rezeptkäufe, Herstellung, Auslage und berechnete Verkäufe | Meilenstein 2; Lern-, Rezept-, Verkaufs- und Kostenregeln |
| 4 | Chaos, Reputation, Gewöhnung, Ereignisse und Gespräche | Meilenstein 3; Wirkungsregeln |
| 5 | Wochenmarkt, Einzelstücke und eigener Stand | Meilenstein 4; Marktregeln |
| 6 | Spielbeginn, Schuldenfristen und alle vier Endtypen | Handelsablauf, Chaosende und Übergangsregeln für beide Welten. In 0.8.0 vor dem Wochenmarkt umgesetzt. |
| 7 | Geprüfte und weitergebbare erste spielbare Fassung | Meilenstein 6 |

### Meilenstein 0 Regeln für den ersten Handelsablauf klären

**Stand:** Für den Tischlerei-Test abgeschlossen. Einkauf, Materialverbrauch, eingefrorene Qualität, lokale Werte, Nachfrage, Produktionslimit, Vorfinanzierung und Prototypverkauf sind in den [Handelsregeln 0.3.0](handelsprototyp-0.3.md) konkretisiert.

Drei Auslagenplätze, unbegrenzte Händlervorräte, kostenlose Lernaktionen, Rezeptkäufe und Analysezugang sind bestätigt. Drei Kundengruppen vergleichen den Spieler mit zwei festen Konkurrenten. Materialpreise verändern sich ab Welttag 8 in festen Wochenzyklen. Das Küchenstuhlbeispiel und Mehrangebotsfälle dienen als verbindliche Rechenproben.

**Weiter offen:** endgültige Balance und weitere gesellschaftliche Ereignisse. Preisangleichung und Rabattaktionen sind seit 0.12.0 spielbar, eigene Modelle der Konkurrenz seit 0.14.0.

### Meilenstein 1 Godot-Projekt und Export einrichten

**Stand:** Grundprojekt und Windows-Release-Testbuild 0.1.0 umgesetzt und abgenommen. Import, Export, automatische Eingabe- und Layoutprüfungen sowie Tastaturbedienung und Fensterschließen des entpackten Builds sind geprüft. Die Mausbedienung im Release-Build wurde zusätzlich vom Nutzer bestätigt. Details: [Entwicklung und Prüfstand](entwicklung.md).

**Umgesetzt:**

- Godot 4.7.2 Standard mit geprüften Windows-x64-Exportvorlagen, GDScript und Compatibility-Renderer eingerichtet.
- Projekt unter `game/` mit App, Hauptmenü, Spielansicht und gemeinsamem Theme erstellt.
- Starten, Zurück, Escape, Beenden, Tastaturfokus und skalierbare Oberfläche mit 1280 × 720 Startgröße und 960 × 540 Mindestgröße umgesetzt.
- PowerShell-7-Werkzeuge für Einrichtung und Windows-Release-Export samt ZIP, Prüfsumme und Fehlerbehandlung erstellt.
- Versionsverwaltung auf `main` eingerichtet; Quellen, Ressourcen, Werkzeuge und Dokumentation im öffentlichen [GitHub-Repository](https://github.com/OnekoSL/ein-shop-zwei-welten) veröffentlicht.

**Fertig, wenn:** Das Projekt im Editor startet und ein exportierter Testbuild unabhängig vom Editor geöffnet und beendet werden kann. Projektstart und Export sind kurz dokumentiert.

### Meilenstein 2 Tagesablauf und Spielzustand umsetzen

**Stand:** In Version 0.2.0 umgesetzt und abgenommen. Beide Stadtkarten, alle zehn Ortsbesuche, Tagesphasen und ein automatischer Spielstand sind vorhanden. Prüfstand und Wiederholungsanleitung: [Entwicklung](entwicklung.md).

**Umgesetzt:**

- Kostenlose Weltwahl zu Rundenbeginn; danach genau ein bestätigter Ortsbesuch in der festen Welt.
- Je Welt eigener Laden, Schmied, Sägewerk, Schneider und Bibliothek. Fachfunktionen folgen in Meilenstein 3.
- Runde beenden → neutrales Ereignis → gespeicherter Tagesabschluss → nächste Weltwahl.
- Nur der aktive Welttag steigt, und erst nach erfolgreichem Speichern. Wiederholte Abschlussaktionen werden abgefangen.
- Gemeinsame Geldbestände, Lager-, Fähigkeits- und Rezeptdaten sowie getrennte geordnete Auslagen; reine Bestandsanzeige im eigenen Laden.
- Eine Partie mit automatisch gespeichertem Anfangsstand und Tagesgrenzen. Fortsetzen beginnt an der Weltwahl; neues Spiel und Verwerfen eines begonnenen Tages verlangen Bestätigung.
- Versionierte JSON-Datei, temporäre Schreibdatei und vorherige gültige Sicherung; lesbare Fehler und ausdrückliche Wiederherstellung.

**Abnahme:** Zwei Tage in unserer Welt und ein Fantasywelt-Tag führen zu nächsten Welttagen 3 und 2. Weltwechsel, zweite Ortsbesuche und doppelte Abschlüsse innerhalb derselben Runde sind ausgeschlossen. Gespeicherte Daten einschließlich gefüllter Lager und Auslagen werden unverändert geladen. Maus, Tastatur, Dialoge und Fenstergrößen wurden geprüft; der entpackte Windows-Build wurde unabhängig gestartet, gespeichert und nach einem vollständigen Neustart fortgesetzt.

**Abgrenzung:** Der Teststart verwendet die vorläufigen Werte aus dem [Testsortiment](testsortiment-und-startbestand.md), keine endgültige Balance. Physischer Lagerzugang und spätere zeitabhängige Wirkungen bei F-06/F-25 bleiben offen. Verschieben von Waren, Lernen, Rezeptkauf und Handel folgen in Meilenstein 3. Das neutrale Ereignis enthält noch keine Gläubiger- oder Chaosregeln.

### Meilenstein 3 Den vollständigen Handelsablauf spielen

**Stand:** Handelsprototyp 0.3.0 umgesetzt. Regeln und Testwerte: [Handelsregeln 0.3.0](handelsprototyp-0.3.md). Abnahme und Buildanleitung: [Entwicklung](entwicklung.md).

- Je Welt drei Materialhändler mit je drei Waren, Mengenwahl, sichtbaren Preisen und Einkauf ins gemeinsame Lager.
- Bibliothek mit einmal kostenlosem Lernen, zusätzlichen Rezeptkäufen und Analysezugang. Gemeinsame Fähigkeiten und Rezepte werden gespeichert.
- Rezept- und Materialauswahl, beliebig viele durch Material begrenzte Bauten sowie gespeicherte Qualität je Exemplar.
- Gruppiertes Lager und drei feste Auslagenplätze pro Welt. Rücknahme und Wechsel über das Lager, eigener Preis und Analyse je Exemplar.
- Drei Kundengruppen und zwei feste Konkurrenten; getrennte Nachfrage-, Limit- und Finanzierungsberechnung. Sämtliche Einnahmen folgen der Finanzierung aller Plätze.
- Wochenpreise ab aktivem Welttag 8, ursprüngliche Kostenwährungen, Prototypverkauf nur bei positiver Nachfrage und fehlender Finanzierung.
- Tagesbericht, vollständiges Verwerfen ungespeicherter Aktionen und verlustfreie Migration kompatibler 0.2.0-Spielstände in Format 2.

**Abnahme:** Das Küchenstuhlbeispiel ergibt 40 € / 240 S, dann 0 € / 360 S und schließlich 0 € / 400 S. Zusätzliche Prüfungen decken mehrere Angebote, Nullnachfrage, Preiswechsel, Lernen, Stoffverbrauch, Analyse, Welttransfer, Ladenisolation, Migration und fehlgeschlagenes Speichern ab. Oberflächen und exportierter Windows-Build werden mit separaten Spielständen geprüft; der tatsächliche Prüfstand steht in der Entwicklungsanleitung.

**Ergänzung 0.13.0.** Von der Auslage führt ein direkter Weg zur Warenanalyse im Werkstattbuch. Für analysierte Angebote lassen sich Preis, Wert und verkaufte Stückzahl nach Welt und Qualität vergleichen. Auch verkaufte Einzelstücke bleiben im Archiv.

**Ergänzung 0.9.0.** Bei bestehender Auslage können Spieler den Laden über die Stadtkarte oder direkt aus der Weltwahl besuchen. Beide Wege kosten genau einen Besuch. Die Buchung für das Geschäftsbuch wird zusammen mit dem Tagesbericht gespeichert. Materialkosten bleiben auch bei weltübergreifender Produktion in der jeweiligen Einkaufswährung.

**Ergänzung 0.7.1.** Bei einem bestehenden Angebot zeigt die Auslage den gültigen Verkaufspreis auch während einer Änderung an. Bis zur Bestätigung mit „Preis setzen“ gilt der bisherige Preis. Der Tagesbericht nennt die Stückpreise und zeigt für jede Währung die Änderung vom Tagesbeginn bis zum Tagesende. Version 0.7.1 verwendete weiterhin Speicherformat 5.

Der [Rohstoffverkauf](handel-und-waehrungen.md) mit 50 % Abschlag ist bestätigt (E-093). In 0.7.1 kauft der ursprüngliche Materialhändler unverbaute Posten aus dem Lager zur Hälfte des festen Basispreises in der Einkaufswährung zurück. Der Verkauf gehört zum Händlerbesuch. Wochenpreise und Aufschläge haben im Test keinen Einfluss auf die Auszahlung. Leere Kassen allein lösen kein automatisches Spielende aus.

### Meilenstein 4 Gesellschaftliche Folgen erfahrbar machen

**Ergänzung 0.13.0.** Oskar und Yuna reagieren auf bestimmte ausgestellte Möbel. Vorführen, Ausweichen und die sofortige Rücknahme ins Lager führen zu unterschiedlichen Gesprächen beim nächsten Besuch desselben Ladens. Die Frage darf offenbleiben. Die [Geschichten](werkstattbuch.md) laufen unabhängig von den persönlichen Aufträgen.

**Ergänzung 0.9.0.** Die Händler reagieren je nach örtlichem Ansehen und Materialwarnungen freundlich, zurückhaltend oder abweisend. Der Spieler kann nach der Lage oder einem persönlichen Thema fragen. Das Gespräch selbst ändert keine Werte. Die Verzweigungen sind damit vor dem Wochenmarkt spielbar. Entscheidungen mit Folgen für Tagesereignisse bleiben offen.

**Testbalance in 0.7.1.** Neugier erhöht die Nachfrage je noch ungewöhnlichem Angebot um 20 %. Das Ergebnis wird kaufmännisch auf ganze Interessenten gerundet. Bei negativen Ereignissen wird die verbleibende Nachfrage weiterhin abgerundet.

**Ergänzung 0.6.0:** Chaosobergrenze 100, günstiger Bereich 20 bis 40, langsame Erholung und zustandsabhängige Gespräche bei allen Materialhändlern sind umgesetzt. Zahlen und Nachfragefaktoren bleiben Testbalance. Das Chaos-Spielende folgt in 0.7.0 gemäß E-092.

**Ergänzung 0.5.0:** Dumpingdefinition und lokale Vergleichskosten sind geklärt. Örtliches Händleransehen, gezielte Rohstoffaufschläge und Rückmeldungen in Händleransicht und Tagesbericht sind umgesetzt. Wiederholung und Aufschlagshöhen verwenden Testwerte; Erholung und weitere Eskalationsstufen bleiben offen. Details: [Reputation und Gespräche](reputation-und-gespraeche.md).

**Stand 0.4.0:** Umgesetzt sind getrenntes Angebots-/Weltchaos, Wachstum um höchstens 1 pro aktivem Welttag, Gewöhnung nach drei aufeinanderfolgenden Angebotstagen, vier Ereignisarten je Welt mit Nachfragewirkung und Speicherung in Format 3. Risiko besteht auch bei null Verkäufen, die inaktive Welt pausiert. Die Zahlen bleiben verborgen. Offen bleiben Preisangleichung durch Gewöhnung, Reputation, Gespräche und konkrete Ereignisentscheidungen. Details und vorläufige Material-/Ereignisbalance: [Chaoswert](chaoswert.md).

**Arbeit:**

- Risiko eines Angebots je Zielwelt bestimmen und dessen Beitrag zum geheimen Chaoswert berechnen. Bereits das Angebot muss wirken können, auch bei null Verkäufen.
- Gewöhnung getrennt von bestehendem Chaos führen. Entwicklung und Einfluss auf lokale Werte oder Preise so festlegen, dass zunehmende Gewöhnung die Preisdifferenz verringert.
- Reputation als eigene Größe führen; Dumpingdefinition, Wiederholung und Folgen zunächst auf eine überschaubare Regel begrenzen.
- Je Welt mindestens ein neutrales Ereignis, ein Ereignis mit Handelsfolgen und ein Chaosfolgeereignis schreiben. Mindestens eine Ereignisentscheidung mit konkreter Wirkung umsetzen.
- Gespräche mit indirekten Hinweisen auf Misstrauen und Händlerverhältnis ergänzen.
- Auswahl und Reihenfolge fester, besonderer und allgemeiner Ereignisse festlegen. Entscheidungen und Verkäufe in einer eindeutigen Reihenfolge abrechnen.
- Verdeckte Werte und Berechnungsgründe für Entwicklung und Tests protokollieren; sie erscheinen nicht in der Spieleroberfläche.

**Fertig, wenn:** Ein sicheres und ein auffälliges Angebot in der Zielwelt unterschiedliche Folgen auslösen. Eine Risikoware kann bei null Verkäufen Chaos verursachen. Wiederholtes Dumping verändert Reputation nach der festgelegten Regel. Gewöhnung verkleinert die vergleichbare Preisdifferenz. Der Spieler erlebt Folgen über Ereignisse und Gespräche; die Zahlenwerte des Chaos bleiben geheim.

**Verbleibende Klärung:** F-14, F-17, F-27, F-31 und F-36 für die Verständlichkeit der Reaktionen, weitere Ereignisentscheidungen und Reputation. Die Preisangleichung aus E-023 ist seit 0.12.0 spielbar. F-16 ist für den Chaos-Test aus 0.6.0 beantwortet, einschließlich langsamer Erholung bei niedrigerem Angebot. Eine automatische Kopplung von Reputation und Chaos bleibt offen.

### Meilenstein 5 Wochenmarkt und Einzelstücke ergänzen

**Arbeit:**

- Markttag und Wochenrhythmus je Welt festlegen und in die Stadtkarte einbauen.
- Ein exotisches, einmaliges Material anbieten. Beim Bau wird es im Produkt gebunden und kann nicht für ein zweites Exemplar verwendet werden.
- Das daraus gebaute Einzelstück über Lager und Auslage insgesamt einmal verkaufen. Danach wird es aus dem Besitz und sämtlichen Angeboten entfernt.
- Den gesetzten Verkaufspreis ohne erneuten Materialkostenabzug gutschreiben; frühere Einkaufsausgaben bleiben in der wirtschaftlichen Betrachtung erhalten.
- Einen mietbaren Marktstand, dessen Abrechnung und das besondere Ereignis umsetzen. Verhältnis zum eigenen Laden und mögliche Mehrfachangebote ausdrücklich regeln.

**Fertig, wenn:** Der Markt nur an den vorgesehenen Tagen verfügbar ist. Ein einmaliges Material lässt sich nicht doppelt verarbeiten und ein Einzelstück auch über beide Welten hinweg nicht doppelt verkaufen. Einkauf und Verkauf ergeben die vorgesehenen Geldänderungen. Der eigene Stand verursacht die vereinbarte Miete und löst das besondere Ereignis aus.

**Stand 0.10.0.** Die Marktregeln und vorläufigen Testwerte stehen in [Wochenmarkt und Aufträge](wochenmarkt.md), E-106 bis E-111.

### Meilenstein 6 Geschichte Schulden und Spielenden verbinden

**Ergänzung 0.13.0.** Das Werkstattbuch hält nach der ersten Abrechnung fest, wo eine Forderung noch aussteht. Die letzte Seite erinnert an die Werkstätten und an erfüllte Bitten oder Begegnungen. Auch ohne diese Geschichten sind alle bisherigen Enden erreichbar.

**Stand 0.9.0.** Seit 0.8.0 startet die Tischlerei mit Waren und leeren Kassen. Vor dem Start wählt der Spieler Leicht, Normal oder Schwer und sieht beide [Forderungen](spielstart-und-geschichte.md). Das Chaosende aus 0.7.0 hat Vorrang (E-094 bis E-098). Omas Brief lässt sich jetzt jederzeit kostenlos nachlesen. Format 7 übernimmt die Formate 1 bis 5 als freies Spiel. Bei Format 6 bleibt die Partie mit oder ohne Omas Erbe erhalten (E-104 und E-105).

**Arbeit:**

- An Welttag 1 stellen die Gläubiger zusätzlich zum normalen Tagesereignis ihre Forderung. Die erste Welt kann frei gewählt werden.
- Startwerte und Schuldenbeträge an der bisherigen Wirtschaft prüfen. Beide Schulden müssen in ihrer jeweiligen Währung durch Handel bezahlbar sein. Prüfen, dass Geldwerte ausschließlich über Warenhandel zwischen Euro und Fantasywährung übertragen werden können; direkter Tausch und zusätzliche Transfermechanismen sind ausgeschlossen (E-053).
- Beim Betreten von Welttag 366 vor jedem weiteren Geschäft abrechnen. Keine vorzeitige Tilgung und keine weiteren Ortsbesuche in der abgerechneten Welt.
- Nach der ersten Zahlung den Teilerfolg sofort und bei erneuter Wahl der abgeschlossenen Welt anbieten. Nach einem ersten Zahlungsausfall bleibt die andere Welt spielbar.
- Bei der Auswertung der [Spielenden](spielenden.md) zwischen einer offenen, bezahlten, gescheiterten und freiwillig aufgegebenen Forderung unterscheiden.
- Vorbereitete Spielstände kurz vor Fälligkeit und vor der Chaosgrenze anlegen.

**Fertig, wenn:** Alle vier Endtypen mit Testspielständen erreichbar sind. Eine noch nicht fällige Schuld zählt nicht als gescheiterte Zahlung. Nur Tagesrunden in einer Welt bringen deren Frist näher; die inaktive Welt pausiert. Ladenzerstörung, Zahlung und Endauswertung funktionieren auch dann, wenn die beiden Fälligkeiten nacheinander erreicht werden.

**Balance prüfen.** Leicht und Normal sollen mit heimischen Rohstoffen möglich sein. Auf Schwer soll das gute Ende die Möglichkeiten beider Welten erfordern. Maßgeblich sind allein die beiden Forderungen.

### Meilenstein 7 Erste spielbare Fassung prüfen und weitergeben

**Stand 0.13.0.** Drei automatisierte Durchläufe mit je 27 Besuchen prüfen Oskars und Yunas Geschichten einschließlich Aufschub, Speichern und Wiedersehen. Die [Web-Beta](web-beta.md) enthält eine eigene Spielseite und Vorschauen für die deutsch- und englischsprachigen Spieleübersichten. Der Export erzeugt ein lokales Paket. Die Veröffentlichung bei Oneko’s Work steht aus.

**Arbeit:**

- Den gesamten Ablauf vom Start bis zu den Enden prüfen; kurze manuelle Partien mit einer Simulation ganzer Schuldenfristen ergänzen.
- Masse, hochwertige Ware, vorsichtige Einführung fremder Materialien und wiederholtes Dumping vergleichen. Prüfen, ob unterschiedliche Handelsweisen sinnvolle Entscheidungen erzeugen und das gute Ende erreichbar ist.
- Speichern und Laden für alle eingeführten Zustände vervollständigen, einschließlich Fähigkeiten, bekannten Rezepten, Prototypqualität, Einzelstücken, Gewöhnung, Reputation, Schulden und ausgelösten Ereignissen.
- Sinnvolle automatisierte Prüfungen für Abrechnung, Tageszähler, einmalige Verkäufe und Endbedingungen ergänzen. Die Bedienung der vollständigen Tagesrunde im exportierten Spiel manuell prüfen.
- Texte, lesbare Menüs, Rückmeldungen bei ungültigen Handlungen sowie Fenstergrößen prüfen.
- Einen PC-Testbuild mit kurzer Spielanleitung und bekannten offenen Punkten bereitstellen. Beobachtungen aus Spieltests in konkrete Folgeaufgaben überführen.
- Auf der Webvorschau die Auslieferung der Spieldateien, Vollbild und Bedienung in verschiedenen Browsern prüfen. Den Spielstand nach einem Neustart, bei gesperrtem Speicher und nach dem Wechsel zwischen Browser und Windows vergleichen. Einen zweiten Spieltab und die Rückkehr zur Spieleübersicht während eines offenen Tages testen.

**Fertig, wenn:** Der exportierte Build kann ohne Editor vom Spielstart bis zu einem Ende gespielt und an Tagesgrenzen gespeichert werden. Abrechnung und Endbedingungen bestehen die vorgesehenen Prüfungen. Blockierende Fehler sind behoben; verbleibende Einschränkungen sind dokumentiert.

## Vorgeschlagene technische Aufteilung

Die Oberfläche zeigt den Zustand und übergibt Spielerentscheidungen an die Spiellogik. Verkauf, Chaos und Endbedingungen werden unabhängig von einzelnen Menüs berechnet. So lassen sich Wirtschaftswerte prüfen und weitere Handwerke ergänzen, ohne den Tagesablauf neu aufzubauen.

| Teil | Aufgabe |
| --- | --- |
| Spielzustand | Gemeinsames Lager, Geld je Währung und gemeinsamer Fähigkeits- und Rezeptstand; aktive Welt sowie getrennte Weltzustände und Auslagen, Schulden und dauerhafte Ereignisfolgen |
| Tagessteuerung | Kostenlose Weltwahl zu Rundenbeginn, feste Welt während der Runde, Besuchsgrenze, Tagesphasen, einmalige Abrechnung und Übergang zum nächsten Tag |
| Bibliothek | Lernfortschritt, Grenze von einmal Lernen pro Besuch und Rezeptkäufe |
| Herstellung | Rezeptzugang, Materialverfügbarkeit, gebaute Exemplare und Einzelstücke |
| Handel | Lokale Preise, Kostenbasis, Tageslimit, Absatz und Gutschriften |
| Weltfolgen | Chaos, Gewöhnung und Reputation gemäß den jeweils festgelegten Regeln |
| Ereignisse und Enden | Auswahl, Reaktionen, feste Termine und Prüfung der Endbedingungen |
| Spielstand | Speichern, Laden, Kennzeichnung der Datenversion, Export und Prüfung importierter JSON-Dateien |
| Oberfläche | Startmenü, Weltwahl, Stadtkarten, Händlerporträts und Gespräche, Bibliothek, Werkstatt, Lager, Auslage, Ereignis, Tagesbericht, Geschäftsbuch, Werkstattbuch und Omas Brief |

**Vorschlag für Daten:** Materialien, Rezepte, Produkteigenschaften und Ereignisdefinitionen als eigene Godot-Resources verwalten. Gebaute Exemplare erhalten stabile Kennungen; Auslagen und Spielstände verweisen darauf. Unveränderliche Definitionen und veränderlicher Spielzustand werden getrennt geführt. Godot stellt Resources als Datencontainer und für die Bearbeitung im Inspector bereit. [Godot Resources](https://docs.godotengine.org/en/stable/tutorials/scripting/resources.html)

**Vorschlag für Geld:** Eurobestände in ganzen Cent und Fantasybestände in ganzen Pfennig führen. Die Anzeige zerlegt diese Werte in die bestätigten Untereinheiten. Produkte referenzieren Materialien und deren Einkaufswährungen; historische Einkaufsausgaben und laufende Stückkosten aus gültigen Preisen werden getrennt geführt. Die Finanzierung verteilt beide Anfangsbestände in Ladenplatzreihenfolge, sämtliche Einnahmen werden erst danach hinzugefügt. Produktwerte und Verkaufspreise bleiben je Welt eigenständig. Die technische Zahlenskala erlaubt keinen Währungstausch.

Menüs lassen sich mit Control-Nodes und Containern aufbauen. Das Speichersystem orientiert sich an Godots Dateizugriff; der erste Testbuild nutzt die Exportfunktion für das gewählte PC-System. [Godot Oberfläche](https://docs.godotengine.org/en/stable/tutorials/ui/index.html), [Spielstände](https://docs.godotengine.org/en/stable/tutorials/io/saving_games.html), [Windows Export](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html)

## Fortschritt und nächste Arbeit

| Punkt | Stand |
| --- | --- |
| Engine und Plattformfamilie | Godot 4.7.2 Standard, Windows x86_64 und Web-Beta ohne Threads, GDScript, Compatibility |
| Roadmap | Stand 0.18.0 |
| Umfang und technische Aufteilung | 18 reguläre und acht exotische Materialien, acht Rezepte, Bibliothek und Handel in beiden Welten |
| Meilenstein 0 | Regelgrundlage für den ersten Handelsablauf festgelegt; endgültige Balance bleibt offen |
| Meilenstein 1 Umsetzung | Grundprojekt und Windows-Testbuild 0.1.0 umgesetzt und abgenommen; Prüfstand in der Entwicklungsanleitung |
| Meilenstein 2 Regelgrundlage | Weltwahl und gemeinsamer Fähigkeits- und Rezeptstand bestätigt; Aufgaben und Abnahme konkretisiert |
| Meilenstein 2 Umsetzung | Tagesablauf, zwei Welten und Spielstände in 0.2.0 umgesetzt und abgenommen; Prüfstand in der Entwicklungsanleitung |
| Meilenstein 3 Umsetzung | Handelsablauf seit 0.3.0, Rohstoffverkauf und erweiterter Tagesbericht seit 0.7.1. In 0.9.0 folgen der direkte Ladenbesuch, das Geschäftsbuch und der kompakte Tagesbericht. Seit 0.13.0 zeigt das Werkstattbuch frühere Messungen analysierter Möbel. |
| Meilenstein 4 Umsetzung | Die Versionen 0.4.0 bis 0.6.0 führen Chaos, Gewöhnung, Ereignisse, Dumping und erste Gespräche ein. Version 0.9.0 ergänzt sechs Händlerpersönlichkeiten, Gesprächsverzweigungen und sichtbare Unruhe. Mit 0.10.0 folgen Erholung des Ansehens und Entscheidungen bei Aufträgen. Seit 0.11.0 folgen Stadtgeschehen, Stammgäste und Kundenreaktionen. Seit 0.12.0 gibt es eine Preisangleichung durch Gewöhnung, Jahreszeiten, Rabattaktionen und Bitten um Holz. Seit 0.14.0 entwickelt die Konkurrenz eigene Modelle. |
| Meilenstein 5 Umsetzung | Wochenmarkt, Einzelstücke, eigener Stand und Aufträge sind seit 0.10.0 spielbar. Seit 0.14.0 gibt es Feste mit Wettbewerben. Seit 0.17.0 gibt es zusätzlich acht Ereigniswochen. |
| Meilenstein 6 Umsetzung | Chaosende seit 0.7.0. Erbe, Schwierigkeitswahl, lokale Abrechnungen, freiwilliger Teilerfolg und Schuldenenden seit 0.8.0. Seit 0.9.0 lässt sich der Brief nachlesen. Das Geschäftsbuch weist Zahlungen an die Gläubiger aus. Seit 0.13.0 ergänzen zwei Geschichten und eine persönliche Schlussseite Omas Erbe. |
| Meilenstein 7 Umsetzung | Die [Balanceprüfung](gewinnobergrenze.md) dokumentiert die automatischen Kampagnen. Die lokale Web-Beta enthält eine Wochenaufgabe. Rückmeldungen von Spielern und die Abnahme auf dem vorgesehenen Webserver stehen aus. |

**Vorschlag für die nächsten Schritte.** Den Warenstart 20 bis 30 Runden lang mit mehreren Weltwechseln spielen. Dabei prüfen, ob Stadtbild und Gespräche die Folgen der Preis- und Warenwahl verständlich machen. Beide Wege in den Laden vergleichen und bei gemischten Zutaten die Buchungen mit beiden Kassen abgleichen. Für die Schlussphase die beiden Reihenfolgen der Abrechnung, die freiwillige Aufgabe und das Weiterspielen bis zum guten Ende prüfen.

Kalendertermine folgen, sobald Umfang und verfügbare Arbeitszeit feststehen. Jeder Meilenstein wird anhand seines spielbaren Ergebnisses und seiner Fertig-Bedingung abgeschlossen. Nach Meilenstein 7 wird entschieden, welche zusätzlichen Handwerke, Inhalte und Gestaltungsschritte in die nächste Fassung kommen.
