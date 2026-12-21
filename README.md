# Ein Shop, zwei Welten

Ein Handelsspiel für Windows und als Web-Beta für Desktop, Notebook und Tablet im Querformat. Du führst Omas Tischlerei in zwei Welten und kannst durch eine magische Tür im Lager zwischen ihnen wechseln.

Öffentliches Repository: [OnekoSL/ein-shop-zwei-welten](https://github.com/OnekoSL/ein-shop-zwei-welten), Hauptbranch `main`.

**Stand 21. Dezember 2026**

**Version 0.18.0 · [Das silberne Farnblatt](docs/verzauberung.md)** führt dich an die Zauberwerkbank. Lotta will hören, wie klein sie früher war. In Oskars Schreibtisch stehen noch die Kerben. Bewahrst du seine Stimme oder bekommt jede Kerbe einen Ton aus Lottas Lied?

**Titel:** „Ein Shop, zwei Welten“ beschreibt die Grundidee. Ein Spieltitel ist noch offen.

## Einblicke ins Spiel

Du erbst zwei Läden, zwei Küchenstühle und Omas Schulden. Du hast in jeder Welt 365 Tage Zeit, um deinen Laden zu retten. Wähle ein Sortiment, lege Verkaufspreise fest und probiere aus, welche Waren du durch die Tür im Lager mitnehmen kannst.

[![Leselicht für die Kinder im Heim](docs/bilder/49-leselicht.png)](docs/verzauberung.md)

[![Die Ankunft eines Drachen](docs/bilder/48-drache.png)](docs/jahresereignisse.md)

[![Oskars Schreibtisch auf der Werkbank](docs/bilder/41-werkbank.png)](docs/bilder/41-werkbank.png)

[![Lumi besucht den Laden in der Winterzeit](docs/bilder/35-winterlicht.png)](docs/bilder/35-winterlicht.png)

[![Frühlingsmesse in unserer Welt](docs/bilder/31-festjury.png)](docs/bilder/31-festjury.png)

[![Die erste Münze in Omas Werkstattbuch](docs/bilder/27-werkstattbuch.png)](docs/bilder/27-werkstattbuch.png)

| Herbst in unserer Welt | Winter in der Fantasywelt |
| --- | --- |
| [![Ahorn am Fluss](docs/bilder/23-herbst.png)](docs/bilder/23-herbst.png) | [![Verschneite Dächer und Laternen](docs/bilder/24-winter.png)](docs/bilder/24-winter.png) |

[![Nela besucht die Tischlerei in der Fantasywelt](docs/bilder/19-nela.png)](docs/bilder/19-nela.png)

[![Drei Händler auf dem Wochenmarkt der Fantasywelt](docs/bilder/15-wochenmarkt-magie.png)](docs/bilder/15-wochenmarkt-magie.png)

| Unsere Welt | Fantasywelt |
| --- | --- |
| [![Fünf Geschäfte in der Sonne mit einem Holzsteg über dem Fluss](docs/bilder/13-stadt-alltag.png)](docs/bilder/13-stadt-alltag.png) | [![Die gleichen fünf Orte bei Laternenlicht in der Fantasywelt](docs/bilder/02-stadtkarte.png)](docs/bilder/02-stadtkarte.png) |

| Schwierigkeit wählen | Omas Brief lesen |
| --- | --- |
| [![Schulden je Schwierigkeitsstufe](docs/bilder/34-schwierigkeit.png)](docs/bilder/34-schwierigkeit.png) | [![Omas Brief nennt die Preise für die ersten Stühle](docs/bilder/09-omas-brief.png)](docs/bilder/09-omas-brief.png) |

| Welt wählen | Geschäftsbuch lesen |
| --- | --- |
| [![Weltwahl mit beiden Schuldenständen am ersten Tag](docs/bilder/01-weltwahl.png)](docs/bilder/01-weltwahl.png) | [![Gewinnverlauf nach zwei Einkäufen und einem Verkaufstag](docs/bilder/12-geschaeftsbuch.png)](docs/bilder/12-geschaeftsbuch.png) |
| Die Welten zählen ihre Tage getrennt. Nur die besuchte Welt rückt einen Tag vor. | Hier bringt das Geschäft Silber ein. Das Eichenholz kostet Euro. |

| Materialien einkaufen | Waren herstellen |
| --- | --- |
| [![Sägewerk mit Holzsorten, Preisen, Mengenwahl und Kaufen-Schaltflächen](docs/bilder/03-materialeinkauf.png)](docs/bilder/03-materialeinkauf.png) | [![Herstellung eines Küchenstuhls aus Eichenholz unserer Welt und magischen Nägeln der Fantasywelt](docs/bilder/04-herstellung.png)](docs/bilder/04-herstellung.png) |
| Händler liefern Rohstoffe ins gemeinsame Lager für beide Welten. | Hier entsteht ein Küchenstuhl aus Eichenholz und magischen Nägeln. |

| Auslage und Verkaufspreise | Tagesabschluss |
| --- | --- |
| [![Küchenstuhl auf Auslagenplatz 1 mit einem Verkaufspreis von 40 Silbergroschen](docs/bilder/05-auslage.png)](docs/bilder/05-auslage.png) | [![Handelsbericht mit fünf verkauften Küchenstühlen, Materialkosten und Erlös](docs/bilder/06-tagesabschluss.png)](docs/bilder/06-tagesabschluss.png) |
| Stelle gebaute Exemplare aus und bestimme ihren Preis – hier 40 Silbergroschen. | Fünf Verkäufe verändern die Kassen um −50 € und +150 Silbergroschen. |

## Prototyp starten

- **Windows** · Nach dem [Build](docs/entwicklung.md#windows-build-erstellen) die portable ZIP unter `build/windows/EinShopZweiWelten-0.18.0-windows-x64.zip` vollständig entpacken und `EinShopZweiWelten.exe` starten.
- **Browser** · Die [Web-Beta](docs/web-beta.md) mit `pwsh -File tools/build_web.ps1` erstellen. Mit `node tools/serve_web.mjs` den lokalen Server starten und die [Spielseite](http://127.0.0.1:8080/spiele/ein-shop-zwei-welten/) im Browser öffnen.
- **Drei Speicherplätze** · Die bisherige Partie liegt auf Platz 1. Wähle einen freien Platz, um eine zweite Partie zu starten. Jeder Platz hat eine eigene Sicherung.
- **Spielstand übertragen** · Im Hauptmenü **Exportieren** wählen. Über **Spielstand importieren** dieselbe JSON-Datei in der anderen Fassung öffnen. Ein neues Spiel und ein Import ersetzen nach Bestätigung die Partie auf dem gewählten Platz. Es gibt keine automatische Synchronisierung.

Die Formate 1 bis 15 bleiben lesbar. Die ersten fünf bleiben im freien Spiel. Ab Format 6 bleiben auch die Erbschaftsdaten erhalten, ab Format 7 das Geschäftsbuch. Frühere Umsätze werden nicht nachträglich geschätzt. Offene Marktaufträge aus 0.10.0 bleiben erhalten. Auch die Bekanntschaften, persönlichen Aufträge und Preisverläufe aus 0.11.0 bleiben erhalten. Die Konkurrenz und die Gewöhnung aus 0.12.0 bleiben bestehen. Das Werkstattbuch aus 0.13.0 bleibt erhalten. Pokale, Baupläne und die Laterne aus 0.14.0 bleiben erhalten. Die Gespräche, Maßanfertigungen und Lumis Erinnerung aus 0.15.0 bleiben erhalten. Reparaturen und Fundstücke aus 0.16.0 bleiben erhalten. Die Jahreschronik aus 0.17.0 bleibt erhalten. Du kannst direkt mit der ersten Lektion in Verzauberung beginnen. Erst das nächste erfolgreiche Speichern schreibt Format 16.

Der Prototyp enthält zwei Stadtkarten, sechs Materialhändler, Bibliotheken, Herstellung, drei Auslagenplätze je Laden, berechnete Verkäufe und automatische Spielstände. Die [Handelsregeln](docs/handelsprototyp-0.3.md), [Chaosregeln](docs/chaoswert.md) und [Händlerreaktionen](docs/reputation-und-gespraeche.md) erklären die Zusammenhänge. Bei Weltchaos 100 in einer der Welten folgt auf den letzten gespeicherten Tagesbericht das Game Over.

### Neu in 0.18.0

- Lerne in der **Fantasybibliothek** einmal Verzauberung. In beiden Läden öffnet **Werkbank → Verzaubern** die [vier Aufträge](docs/verzauberung.md). Jeder Gast bringt das Material mit und kommt nach der Übergabe wieder.
- **Leselicht**, **Herdwärme** und **Nachklang** kannst du vor der Übergabe ausprobieren. Vergleiche beide Varianten, sieh die Wirkung direkt am Werkstück und höre dir die Klänge an.
- In [Omas Werkstattbuch](docs/werkstattbuch.md#das-silberne-farnblatt) führt ein zweites Farnblatt zur Kinderbank. Die kleine Tür unter der Theke bewahrt eine weitere Erinnerung.
- In der [Web-Beta](docs/web-beta.md) kannst du die Effekte auf **Ruhig** stellen. Bei der Wochenaufgabe **Ein Licht für beide Läden** zählt ein übergebenes Einzelstück pro Welt.
- Die [Balanceprüfung](docs/gewinnobergrenze.md#welcher-lerntag-lohnt-sich-für-verzauberung) umfasst 158 Partien. Auch mit vier Einzelstücken und acht Spenden sind alle vier Stufen zu schaffen.

### Seit 0.17.0

- **[Jahreschronik](docs/jahresereignisse.md)** · Unter **Kalender** siehst du die acht Termine. In unserer Welt öffnet das Rathaus an Tag 43, in der Fantasywelt kehren die Waldgeister an Tag 57 zurück. Die bisherigen Handwerksfeste bleiben erhalten.
- **Stadtgeschehen** · Wähle bei einem Besuch in der jeweiligen Stadt ein Projekt. Hilf an einem späteren Tag derselben Woche persönlich oder spende Material. Deine Wahl wirkt sich auf die nächste Geschichte und auf das Verhältnis zur Konkurrenz aus.
- **[Omas Rathausmappe](docs/werkstattbuch.md#die-rathausmappe)** · Vier Spuren führen bis ins Kinderheim. Verpasste Blätter kannst du nachholen.
- **[Web-Beta](docs/web-beta.md)** · Der bebilderte Jahreskalender begleitet die Partie auch offline. Die Vorschau auf der Testseite lässt sich ohne Spielstart öffnen.

Die [Balanceprüfung](docs/gewinnobergrenze.md#was-kosten-die-acht-jahresereignisse) umfasste in 0.17.0 145 Partien. Auch mit allen acht Projekten lassen sich auf jeder Stufe beide Läden retten. Bei acht Spenden auf Unmöglich waren in der erfolgreichen Testpartie beide Forderungen erst an Tag 365 gedeckt.

### Seit 0.16.0

- Lerne **Reparatur** in der Fantasybibliothek. In beiden Läden kannst du nun Holzschäden und alte Handwerkszeichen untersuchen. Für eine Restaurierung brauchst du einen Materialposten und einen freien Arbeitsplatz.
- **Oskar, Tarek, Borin und Nela** bringen persönliche Erinnerungsstücke. Welche Spuren bewahrst du beim Reparieren? Deine Wahl verändert die Geschichten im [Werkstattbuch](docs/werkstattbuch.md).
- **Jost** verkauft auf dem Wochenmarkt fünf Arten beschädigter Möbel. Manchmal steckt ein Bauplan im Schreibtisch, manchmal hat der Holzwurm ganze Arbeit geleistet. Der erste Besuch ist an Tag 7.
- An der **Werkbank** kannst du Vorher und Nachher vergleichen. Für die eigenen Fundstücke gibt es zwei Dekorationsplätze pro Laden. Auf dem Wochenmarkt kannst du sie als Einzelstücke verkaufen.
- Nach **Der erste Besucher** führt dich Lumi zur kleinen Tür unter der Theke. Klopfe dreimal an.

| Jost am Brunnen | Ein restaurierter Spiegel |
| --- | --- |
| [![Jost auf dem Wochenmarkt](docs/bilder/40-troedel.png)](docs/bilder/40-troedel.png) | [![Spiegel mit Mondholzrahmen](docs/bilder/42-wandspiegel.png)](docs/bilder/42-wandspiegel.png) |

Die [Balanceprüfung](docs/gewinnobergrenze.md#was-kosten-die-restaurierungen) umfasste in 0.16.0 136 Partien. Mit vier persönlichen Restaurierungen und einem Trödelverkauf waren beide Schulden auf Unmöglich erst an Tag 365 gedeckt. Die Beträge aller vier Stufen bleiben unverändert.

### Seit 0.15.0

- **Kommunikation** · In der Bibliothek der Fantasywelt kannst du die neue Magie lernen. Der Unterricht kostet einen Besuch. Am selben Tag kannst du zusätzlich Baupläne kaufen.
- **[Vier neue Gäste](docs/gaeste-der-anderen-welt.md)** · Fenja, Borin, Aelira und Lumi besuchen deinen Fantasyladen am zweiten und fünften Tag jeder örtlichen Woche. Du erreichst sie über **Gäste** oder direkt über die Figur in der Auslage.
- **[Maßanfertigungen](docs/massanfertigungen.md)** · Vereinbare einen Preis und einen Termin in 3, 7 oder 14 Tagen. Ein Stück mit dem gewünschten Material, aber zu niedriger Qualität bringt nur den halben Preis. Verpasst du den Termin, verfällt der Auftrag.
- **Vier Jahreszeiten in der Werkstatt** · Die Dekoration wechselt mit dem örtlichen Kalender. Durchs Fenster siehst du Regen oder Schnee. Besucher nehmen ausgestellte Stücke unter die Lupe.
- **Der erste Besucher** · Sobald die Messingschwalbe wieder leuchtet und du Lumi verstehst, wartet eine neue Erinnerung im Fantasyladen.

| Fenja hört dir zu | Aelira im Herbst |
| --- | --- |
| [![Ein Gespräch mit Fenja](docs/bilder/36-fenja.png)](docs/bilder/36-fenja.png) | [![Aelira betrachtet einen Küchenstuhl](docs/bilder/37-herbstbesuch.png)](docs/bilder/37-herbstbesuch.png) |

Die [Web-Beta](docs/web-beta.md) enthält neue Wochenziele, eine freiwillige lokale Bestenliste, eine Lupe für Touchgeräte und wechselnde Ladetipps. Zum Offline-Spielen bei der ersten Einrichtung auf **Offline bereit** warten. Alle Spielstände bleiben lokal.

Die [Balanceprüfung](docs/gewinnobergrenze.md) umfasst 128 vollständige Partien. Jede Stufe wurde auch mit den vier neuen Aufträgen durchgespielt. Leicht und Normal bleiben mit örtlichen Waren lösbar. Für das gute Ende auf Schwer und Unmöglich brauchst du beide Welten.

### Seit 0.14.0

- **[Acht Stadtfeste](docs/handwerksfeste.md)** · Der Kalender kündigt den nächsten Festtag zwei Wochen vorher an. Jede Stadt feiert an ihren Tagen 28, 119, 210 und 301.
- **Handwerkswettbewerbe** · Zeig der Jury ein eigenes Möbel aus dem Lager. Du kannst einen Pokal und einen Bauplan gewinnen, auch ohne einen Stand zu mieten.
- **Vier neue Möbel** · Probiere Bücherregal, Schreibtisch, Himmelbett und Schaukelstuhl aus. Alle Baupläne sind auch in der Bibliothek zu haben.
- **[Konkurrenz und Begegnungen](docs/konkurrenz.md)** · Wie reagierst du, wenn die Konkurrenz deinen Bestseller nachbauen will? Entscheide auch über ein Hochzeitsgeschenk, Restposten, eine Materialprobe und die Vorbereitung auf ein Unwetter.
- **Omas Messingschwalbe** · Nach den Geschichten von Oskar und Yuna kannst du die Laterne in drei Schritten reparieren. Danach leuchtet sie in beiden Werkstätten.

| Sternenlichtfest | Omas Laterne |
| --- | --- |
| [![Wettbewerb im Winter](docs/bilder/32-sternenlichtfest.png)](docs/bilder/32-sternenlichtfest.png) | [![Die Messingschwalbe leuchtet](docs/bilder/33-messingschwalbe.png)](docs/bilder/33-messingschwalbe.png) |

**Unmöglich** verlangt 291.000 € und 3.260 GM. Die [Balanceprüfung](docs/gewinnobergrenze.md) umfasste in 0.14.0 124 vollständige Partien. Leicht und Normal bleiben mit heimischen Rohstoffen gewinnbar. Schwer und Unmöglich erfordern Handel zwischen den Welten. Die [Web-Beta](docs/web-beta.md) bietet außerdem eine freiwillige Wochenaufgabe mit gleichem Startwert für alle.

### Seit 0.13.0

- **[Omas Werkstattbuch](docs/werkstattbuch.md)** sammelt Erinnerungen an deinen ersten Verkauf, die eigene Herstellung und den Wochenmarkt. Lesen kostet keinen Tag. Auch mit rein heimischen Materialien kannst du Omas Geschichte entdecken.
- **Zwei Spuren** führen zu Oskar und Yuna. Oskar hört in unserer Welt einen Stuhl mit magischen Nägeln summen. Yuna sucht in der Fantasywelt nach dem Zauber auf einer Holztruhe mit Edelstahlnägeln.
- **Deine Antwort** prägt das Wiedersehen im Laden. Zeig dein Handwerk, weiche aus oder hol das Stück ins Lager. Ein leerer Auslagenplatz bringt an diesem Tag keinen Umsatz.
- **Die Warenanalyse** zeigt für jede Welt den Anfangswert, den letzten erfassten Wert und den heutigen Wert. Vergleiche die Preise der jüngsten Angebote mit dem tatsächlichen Absatz.
- **Die letzte Seite** erinnert nach der Abrechnung an deine Läden und die Menschen, denen du begegnet bist. Alle vier Spielenden bleiben auch ohne die Geschichten erreichbar.

| Oskar hört etwas | Werte und Absatz beider Welten |
| --- | --- |
| [![Oskar fragt nach dem Stuhl](docs/bilder/28-oskar.png)](docs/bilder/28-oskar.png) | [![Warenanalyse für die beiden Werkstätten](docs/bilder/29-warenanalyse.png)](docs/bilder/29-warenanalyse.png) |

Die [Balanceprüfung](docs/gewinnobergrenze.md) umfasste in 0.13.0 112 vollständige Partien. Leicht und Normal sind mit örtlichen Waren zu schaffen. Auf Schwer braucht die Fantasywerkstatt Verkäufe mit fremdem Material. Omas Forderungen bleiben unverändert.

### Seit 0.12.0

- **[Konkurrenz](docs/konkurrenz.md)**. Frank und Isabel sowie Brina und Silvan verfolgen deine Verkäufe. Läuft ein Modell besonders gut, geben sie gelegentlich Rabatt auf die passende Möbelgruppe. Auf dem Wochenmarkt kannst du auch ohne eigenen Stand mit ihnen sprechen.
- **Eine Bitte um Holz**. Isabel hat für die Hochzeitstafel das falsche Holz bekommen. Lieferst du fünf Posten Eiche zum Wochenpreis, verlangst du mehr oder sagst du ab? Eure Beziehung beeinflusst spätere Rabatte.
- **[Gewöhnung](docs/handel-und-waehrungen.md)**. Wenn die Kundschaft fremde Materialien kennenlernt, kann der Importaufschlag sinken. Die Analyse zeigt den Anfangswert und den aktuellen Wert. Du bestimmst den Verkaufspreis.
- **[Vier Jahreszeiten](docs/bildgestaltung-jahreszeiten.md)**. Jede Welt hat einen eigenen Kalender. Während in der einen Stadt das Laub fällt, kann in der anderen noch Frühling sein. Bei Waldbränden und Holzknappheit wird Holz teurer. Schneestürme verteuern für einen Tag alle regulären Rohstoffe vor Ort.
- **[Spielbalance](docs/gewinnobergrenze.md)**. Mit heimischen Rohstoffen lassen sich auf Leicht und Normal beide Läden retten. Schwer erfordert Handel zwischen den Welten. Die Forderungen der Gläubiger bleiben gleich.

| Isabel benötigt Eichenholz | Brina und Silvan auf dem Wochenmarkt |
| --- | --- |
| [![Entscheidung über fünf Posten Eichenholz](docs/bilder/25-holzbitte.png)](docs/bilder/25-holzbitte.png) | [![Gespräch in der Fantasywelt](docs/bilder/26-konkurrenz.png)](docs/bilder/26-konkurrenz.png) |

### Seit 0.11.0

- **[Stammgäste](docs/spielablauf.md#freiwilliger-besuch-von-stammgästen)** besuchen dich am dritten und siebten Tag jeder örtlichen Woche. Klicke im Laden auf die Figur oder öffne **Stammgäste**. Am Markttag kannst du sie auch am gemieteten Stand treffen. Jede der sechs Figuren hat drei Kapitel und [eigene Porträts](docs/bildgestaltung-stammgaeste.md).
- **Persönliche Bitten** kannst du mit freier Holzwahl annehmen, mit einem bestimmten Holz für mehr Geld und Vertrauen erfüllen oder ablehnen. Der Kalender zeigt die Lieferfrist neben der eines möglichen Marktauftrags.
- **[Stadtereignisse](docs/spielablauf.md#stadtgeschehen-und-kundenstimmen)** verändern die Nachfrage im Laden. Schon vor der Ortswahl erfährst du etwa von einer Hochzeit oder einem Runenturnier. Eine Kundenstimme kann im Tagesbericht Hinweise zum Preis oder zum Material geben.
- **Geschäftsbuch** mit Preisvergleich und Absatz pro Produkt über 7 oder 28 örtliche Tage oder die ganze aufgezeichnete Partie. Das Tagesziel zeigt, wie viel Geld bis zur Abrechnung im Schnitt noch pro Welttag fehlen würde.
- Die **[Balanceprüfung](docs/gewinnobergrenze.md)** umfasst zehn Referenzpartien und 60 Varianten mit unterschiedlichen Zufallsstarts, Standpreisen und Aufträgen. Die Schulden bleiben unverändert.

| Kunos Bitte am Stand | Eine Hochzeit verändert die Nachfrage |
| --- | --- |
| [![Kuno braucht einen Küchenstuhl](docs/bilder/20-kuno.png)](docs/bilder/20-kuno.png) | [![Die Stadtkarte kündigt eine Hochzeit an](docs/bilder/21-hochzeit.png)](docs/bilder/21-hochzeit.png) |

[![Preisvergleich und Absatz je Welt](docs/bilder/22-absatz.png)](docs/bilder/22-absatz.png)

### Seit 0.10.0

- **[Wochenmarkt](docs/wochenmarkt.md)** an jedem siebten Tag je Welt. Die Weltwahl kündigt den nächsten Markt an. Auf der Stadtkarte links **Wochenmarkt** auswählen und **Betreten** drücken.
- **Acht seltene Rohstoffe** von zwölf wechselnden Händlern. Schon ein exotischer Posten macht ein Möbelstück zum Einzelstück. Es wird nur einmal verkauft.
- **Eigener Stand** mit drei Plätzen für 50 € oder 40 S. Die Miete geht sofort ab. Unverkaufte Möbel kehren in das Lager zurück. Du kannst im selben Besuch einkaufen.
- **Aufträge** mit Vorschuss, verhandelter Lieferfrist und Folgen für das Ansehen. Der [Kalender](docs/bilder/17-kalender.png) zeigt beide Welten. Über **Auftrag** kannst du bestehende Bestellungen ab dem Folgetag im Laden oder am Markt ausliefern.
- **[Balanceprüfung](docs/gewinnobergrenze.md)** für den Wochenmarkt. Auf Leicht und Normal reichen heimische Materialien aus. Auf Schwer braucht die Fantasywelt Importe.

| [Wochenmarkt in unserer Welt](docs/bilder/16-wochenmarkt-alltag.png) | [Anfrage in der Fantasywelt](docs/bilder/18-marktauftrag.png) |
| --- | --- |
| ![Drei Marktstände mit knappem Vorrat](docs/bilder/16-wochenmarkt-alltag.png) | ![Ein Auftrag für eine Truhe aus Drachenholz](docs/bilder/18-marktauftrag.png) |

### Seit 0.9.0

- **Zwei illustrierte Städte.** Vom [Titelbild](docs/bilder/14-titel.png) bis zur leicht isometrischen Stadtkarte folgt die [Bildgestaltung](docs/bildgestaltung.md) dem Anime-Bilderbuchstil. Bei Unruhe verändert sich die Stimmung auf den Straßen.
- **Einrichten und verkaufen.** Die Vorschau zeigt, wie Holz, Stoff und Nägel dein Möbelstück verändern. In der Werkstatt führt ein Klick auf einen der drei Teppiche zum jeweiligen Platz. Kurze Animationen begleiten Herstellung und Verkauf.
- **Sechs Händler.** Frag Jule im Sägewerk, was sie mit Restholz macht. Auch die anderen Händler haben eigene Gesprächsthemen. Der Ton ihrer Antworten hängt von deinem Ansehen ab.
- **Kürzere Tage.** Mit bestückter Auslage kannst du von der Weltwahl direkt zum Laden gehen. An ruhigen Abenden öffnet sich die Tagesbilanz sofort. **Einzelheiten anzeigen** schlüsselt Verkäufe und Einkäufe auf.
- **Geschäftsbuch und Brief.** Oben im Spiel kannst du Omas Brief nachlesen und Einnahmen, Ausgaben sowie Gewinnverlauf je Währung prüfen. Filter zeigen die Buchungen der jeweils besuchten Welt. Zahlungen an die Gläubiger sind getrennt ausgewiesen.

### Seit 0.8.0

- **Omas Erbe.** Alle vier Stufen beginnen mit leeren Kassen, einem Kiefern- und einem Fichtenstuhl sowie den Rohstoffen für zwei weitere Stühle. Für den ersten Verkauf im eigenen Laden **Auslage** öffnen und den Preis selbst festlegen.
- **Schwierigkeit.** Auf Leicht und Normal reichen heimische Rohstoffe für beide Forderungen aus. Auf Schwer und Unmöglich erfordert das gute Ende den Handel zwischen beiden Welten. Die [Beträge und ihre Berechnung](docs/spielstart-und-geschichte.md) stehen vor dem ersten Zug fest.
- **Abrechnung.** In jeder Welt erscheinen am Abend von Tag 1 die Gläubiger. Zu Beginn des jeweiligen Tages 366 wird automatisch abgerechnet. Nur die aktive Welt zählt weiter.
- **Teilerfolg.** Nach der ersten bezahlten Schuld kannst du [für immer in dieser Welt bleiben](docs/bilder/10-teilerfolg.png) oder den zweiten Laden retten. Solange die andere Forderung offen ist, führt **Zurückkehren** wieder zur Entscheidung. [Alle vier Spielenden](docs/spielenden.md) bleiben nach einem Neustart abrufbar.

### Seit 0.7.1

- **Zu viel Holz gekauft?** Wähle beim ursprünglichen Händler die Menge und dann **Verkaufen**. Für unverbaute Rohstoffe erhältst du 50 % des festen Basispreises in der Einkaufswährung. Zwei Posten Kiefernholz bringen 5 €. Der Händler zeigt den [Rückkaufpreis](docs/bilder/07-rohstoffverkauf.png) vorab an.
- **Neugier** kann auch bei einem einzelnen ungewöhnlichen Angebot zu mehr Verkäufen führen. Aus drei Interessenten werden beim aktuellen Bonus vier. Tageslimit und verfügbares Geld begrenzen weiterhin den Absatz.
- **Auslage und Tagesbilanz** zeigen den gültigen Stückpreis. Bei bestehenden Angeboten übernimmt **Preis setzen** die Änderung. Der Tagesabschluss zeigt getrennt für Euro und Silbergroschen, was hinzugekommen oder abgeflossen ist.

Für Entwicklung und erneuten Export: [Einrichtung, Build und Prüfungen](docs/entwicklung.md). Verwendet werden Godot 4.7.2 Standard, GDScript und der Compatibility-Renderer für Windows x86_64. Engine, Importcache und Buildausgaben sind nicht Teil der Versionsverwaltung.

## Gesicherter Ausgangspunkt

- Die Grundidee ist ein Spiel mit einem Shop und zwei Welten.
- Der Spieler ist ein Isekai-Charakter und tritt das Erbe seiner Oma an. Einfache, zum Geschäft passende Waren bilden sein Startkapital (E-026 und E-030).
- Das geerbte Geschäft hat einen Laden in unserer Welt und einen in einer Fantasywelt.
- Das Geschäftskonzept richtet sich auf Handwerksbetriebe aus: Tischler, Bäcker, Fleischer, Alchemie, Töpferei, Schmied, Atelier und Schneider. Der Spieler kauft Rohstoffe und stellt daraus Produkte her (E-033). Rezepte nennen Materialarten ohne Mengenangaben, etwa Stuhl = Holz + Nägel. Die Qualität ergibt sich aus Materialien und Fähigkeiten der Spielfigur (E-054). Die Materialwahl beeinflusst außerdem den Chaoseinfluss; Qualität und Chaoseinfluss bestimmen den Produktwert. Gebautes kommt ins Lager; der Spieler wählt ein Exemplar für die Auslage, das bei normalen Verkäufen erhalten bleibt (E-038 und E-039). Das Mikromanagement soll möglichst klein bleiben.
- Der Spieler muss geeignete Waren finden und in beiden Welten verkaufen können.
- Jede Welt hat einen eigenen Chaoswert von 0 bis 100. Mäßig auffällige Waren erzeugen bei Angebotschaos 20 bis 40 und Weltchaos höchstens 40 zusätzliche Nachfrage; hohe Unruhe schadet. Bei niedrigerem Angebot sinkt Weltchaos nach drei aktiven Tagen um einen Punkt.
- Der Einfluss umfasst eine Mischung aus wirtschaftlichen Folgen, fremder Technik oder Magie und dem möglichen Bekanntwerden der anderen Welt.
- Die Idee wirkt zunächst einfach, birgt aber Potenzial und komplexe Probleme.
- Das Konzept wird weiter ausgearbeitet; Grundprojekt, Tagesablauf, Spielstände und der vollständige erste Handelsablauf sind umgesetzt.
- Die Umsetzung erfolgt in Godot, zunächst als PC-Spiel (E-046). Die [Roadmap](docs/roadmap.md) beschreibt den vorgeschlagenen Weg zur ersten spielbaren Fassung.
- Für den ersten Tischlerei-Test liefern Schmied, Sägewerk und Schneider jeweils drei verschiedene Materialien (E-063 und E-065). Eine Bibliothek ermöglicht Wertverbesserungen und Rezeptkäufe; pro Besuch ist einmal Lernen zusätzlich zu Rezeptkäufen möglich (E-064 und E-066). [Testsortiment und Startbestand](docs/testsortiment-und-startbestand.md) enthält vorgeschlagene Materialien, Preise und Teststartwerte.
- Beim Bau werden Materialien verbraucht; für weitere Prototypen werden sie erneut gekauft (E-047). Beim Ausstellen wandert der Prototyp aus dem Lager in die Auslage (E-050). Zusätzliche Verkäufe benötigen vorab Geld für sämtliche Materialkosten in den ursprünglichen Einkaufswährungen; deren Höhe folgt den gültigen Materialpreisen (E-049 und E-061). Reicht das Produktionsbudget für kein weiteres Produkt und besteht Nachfrage, wird der Prototyp selbst ohne erneuten Materialkostenabzug verkauft und das Angebot endet (E-051). Bei null Nachfrage bleibt er stehen (E-060). Nach einer noch finanzierbaren Teilmenge bleibt er in derselben Runde erhalten (E-052). Das [Küchenstuhlbeispiel](docs/herstellungs-kosten-verkaufsregeln.md) zeigt die vollständige Abrechnung.
- Die Dokumentation wird in Markdown-Dateien geführt.
- Eine Aktion ist der Besuch eines anderen Ladens, des Wochenmarkts oder des eigenen Geschäfts. Die dort vorgesehenen Tätigkeiten gehören zu diesem Besuch (E-013).
- Ein Tageszug beginnt mit der kostenlosen Weltwahl; dafür ist kein vorheriger Ladenbesuch nötig. Danach bleibt die Welt für diese Runde fest (E-067). Es folgen Stadtkarte und ein Ortsbesuch. Der Spieler erledigt seine Tagesgeschäfte und beendet die Runde. Danach folgt ein Ereignis mit Reaktion und gegebenenfalls Entscheidung; zuletzt wird der Tagesabschluss präsentiert (E-032).
- Fähigkeiten und gekaufte Rezepte gelten gemeinsam in beiden Welten (E-068). Der Lernfortschritt zählt beim Bau neuer Prototypen auch in der anderen Welt; bestehende behalten ihre gespeicherte Qualität (E-055).
- Alle eingekauften Waren landen im gemeinsamen Lager (E-014).
- Der eigene Laden verkauft nur bei dessen Besuch in der aktiven Welt. Während eines Händlerbesuchs oder eines anderen Ortsbesuchs und in der inaktiven Welt gibt es keine Ladenverkäufe oder dafür anfallende Produktionskosten (E-056).
- Alle Angebote teilen die Geldbestände vom Beginn der Abrechnung in Ladenplatzreihenfolge. Frühe Plätze erhalten zuerst Produktionsbudget; sämtliche Einnahmen werden erst nach allen Plätzen gutgeschrieben und finanzieren keine weiteren Produkte derselben Runde (E-059 und E-062).
- Prototypen werden über das gemeinsame Lager zurückgenommen und gewechselt. Nur die Auslage des besuchten eigenen Ladens der aktiven Welt lässt sich bearbeiten. Für dieselbe Variante in beiden Läden müssen zwei separate Prototypen gebaut werden (E-057 und E-058).
- Das gemeinsame Lager hat praktisch unbegrenzt Platz. Der Spieler wählt gebaute Exemplare für seine Auslage; normale Verkäufe zusätzlicher Produkte verbrauchen diese nicht. Der Tagesabsatz hängt vom gesetzten Preis und verborgenen Produktwert ab und wird durch Tageslimit und finanzierbare Anzahl begrenzt. Das Tageslimit ist umgekehrt proportional zur Qualität: günstigere Materialien erlauben Masse, hochwertige Waren haben ein niedrigeres Limit (E-045). Materialabzüge und Verkaufsgutschriften werden je Währung getrennt geführt (E-049). Analyse zeigt den Produktwert in Goldmark und Euro. Einzelstücke entstehen aus einmaligen, exotischen Wochenmarkt-Materialien. Sie werden tatsächlich nur einmal verkauft; dabei wird der volle Verkaufspreis ohne erneuten Materialkostenabzug gutgeschrieben (E-043 und E-044). Ebenso wird ein Prototyp bei fehlender Finanzierung selbst verkauft (E-051).
- Die Fantasywelt nutzt Goldmark, Silbergroschen und Pfennig; unsere Welt nutzt Euro und Cent. Geldwerte können ausschließlich indirekt über Warenhandel zwischen den Währungen übertragen werden: in einer Währung bezahlen und in der anderen verkaufen, in beide Richtungen (E-053). Ein direkter Währungstausch und andere Transfermechanismen sind ausgeschlossen. Pfennig und Cent dienen als Größenvergleich; Warenpreise bilden den jeweiligen Wert in jeder Welt ab (E-015 bis E-017).
- Die Chaoswerte bleiben geheim. Der Spieler entdeckt Auswirkungen durch Ereignisse am Rundenende und indirekte Gesprächshinweise in fremden Geschäften. Lernen aus Fehlentscheidungen, auch aus einer Niederlage ohne gesonderte Vorabwarnung, gehört zum gewünschten Spielerlebnis (E-020 und E-021).
- Wiederholte Dumpingpreise verschlechtern das Ansehen bei Händlern (E-022). Dumping bedeutet mindestens 20 % unter örtlichem Produktwert oder unter lokalen Vergleichskosten. Händler verteuern zuerst die benötigten Rohstoffe (E-086 bis E-088); diese Reaktion ist in 0.5.0 mit vorläufigen Testwerten umgesetzt.
- Die Preisdifferenz einer Ware zwischen beiden Welten ist ein wichtiger Gewöhnungsindikator: Mit zunehmender Gewöhnung wird der Unterschied kleiner (E-023).
- Das Angebot von Risikowaren erhöht Chaos, wenn Waren in der Zielwelt zu merkwürdig sind oder andere Waren wertlos machen. Ogerfleisch in unserer Welt und eine Uhr in der Fantasywelt sind weitere Beispiele (E-024 und E-025).
- Im Lager findet der Spieler Omas Warnbrief vor Chaos. Die Gläubiger erscheinen je Welt an Tag 1 und genau 365 Tage später an Tag 366 erneut. Vorzeitige Tilgung ist ausgeschlossen; beim zweiten Besuch nehmen sie das Geld oder bei Nichtzahlung den betroffenen Laden auseinander (E-027 bis E-029).
- Vier Endtypen sind bestätigt: vorzeitiges Game Over durch zu hohes Chaos, Game Over bei zwei unbezahlten Schulden, Sieg mit Verbleib in der Welt einer bezahlten Schuld und das gute Ende bei beiden bezahlten Schulden. Eine neue Aufgabe nach dem guten Ende ist optional (E-031, I-069).

## Dokumente

| Datei | Zweck |
| --- | --- |
| [Das silberne Farnblatt](docs/verzauberung.md) | Zauberwerkbank, Vorschau und Wiedersehen in beiden Läden |
| [Ideensammlung](docs/ideensammlung.md) | Nach Themen sortierte Ideen zu Spielstart, Fähigkeiten, Shop und Lager, Stadtkarten, Handel und Rundenende |
| [PDF Abgleich](docs/pdf-abgleich.md) | Überschneidungen, neue Überlegungen und abweichende Varianten aus dem beigefügten Spielkonzept |
| [Spielidee](docs/spielidee.md) | Grundgedanke, gewünschtes Spielerlebnis und Profil des Spiels |
| [Spielstart und Geschichte](docs/spielstart-und-geschichte.md) | Omas Erbe, Warenbestand als Startkapital, Warnbrief und Schuldenforderungen beider Welten |
| [Spielenden](docs/spielenden.md) | Die vier Endtypen, Zahlungsergebnisse beider Welten und mögliche Fortsetzung nach dem guten Ende |
| [Spielablauf](docs/spielablauf.md) | Spielerrolle, Ziele, Handlungen und wiederkehrender Ablauf |
| [Welten und Shop](docs/welten-und-shop.md) | Eigenschaften der Welten, ihre Verbindung und zentrale Regelprobleme |
| [Handel und Währungen](docs/handel-und-waehrungen.md) | Magisches Lager, direkte Bestückung beider Geschäfte, Währungsstufen und eigene Warenpreise je Welt |
| [Handwerk und Herstellung](docs/handwerk-und-herstellung.md) | Handwerksbereiche, Rohstoffkauf, Herstellung und Einbindung in Tagesablauf und Lager |
| [Testsortiment und Startbestand](docs/testsortiment-und-startbestand.md) | Drei Waren je Materialhändler, vorgeschlagene Testpreise, Bibliothek, Rezeptangebot und Teststart für die Tischlerei |
| [Herstellung und Verkauf mit Kostenrechnung](docs/herstellungs-kosten-verkaufsregeln.md) | Bestätigtes Küchenstuhlbeispiel mit gemischten Materialkosten, Vorfinanzierung, Lager und Auslage sowie Prototypverkauf |
| [Nachfrage und reagierende Konkurrenz](docs/nachfrage-und-konkurrenz.md) | Entwurf für Kundengruppen, preisabhängige Kaufentscheidungen, Anpassungen anderer Geschäfte und Marktfolgen von Chaos |
| [Chaoswert](docs/chaoswert.md) | Bedeutung des Chaoswerts, bestätigte Beispiele und offene Regeln |
| [Reputation und Gespräche](docs/reputation-und-gespraeche.md) | Indirekte Hinweise in fremden Geschäften und soziale Folgen wiederholter Dumpingpreise |
| [Offene Fragen](docs/offene-fragen.md) | Zentrale Fragen mit stabilen IDs und vorgeschlagener Reihenfolge |
| [Entscheidungen](docs/entscheidungen.md) | Bestätigte Festlegungen mit Begründung und Herkunft |
| [Planung](docs/planung.md) | Nächste Arbeitsschritte und Kriterien für einen ersten Konzeptstand |
| [Roadmap](docs/roadmap.md) | Umsetzung in Godot für PC mit vorgeschlagenem Umfang, Meilensteinen, Abhängigkeiten und Abnahmekriterien |
| [Entwicklung und Testbuild](docs/entwicklung.md) | Godot-Einrichtung, reproduzierbarer Windows-Export, Bedienung, Tests und aktueller Prüfstand |

## Umgang mit der Dokumentation

- **Bestätigt:** ausdrücklich festgelegt; die Grundlage steht im Entscheidungsprotokoll.
- **Vorschlag:** eine Möglichkeit zur Diskussion, noch keine Festlegung.
- **Offen:** benötigt eine Antwort oder eine Entscheidung.

Offene Fragen werden zentral in `docs/offene-fragen.md` geführt. Antworten werden in das zuständige Konzeptdokument übernommen. Verbindliche Festlegungen erhalten zusätzlich einen Eintrag in `docs/entscheidungen.md`.

Neue Ideen bleiben als Vorschläge erkennbar. Widersprüche werden festgehalten und geklärt, bevor abhängige Regeln weiter ausgearbeitet werden.

## Einstieg

Weitere Einfälle werden zunächst in der [Ideensammlung](docs/ideensammlung.md) eingeordnet. Die Sammlung behandelt Shopauswahl und magische Startfähigkeiten, zwei Stadtkarten, Tageszüge, Zeit nur in der aktiven Welt sowie Geschäfte, Produktionsstätten und einen Wochenmarkt. Der frühere Wechselort-Vorschlag im Shop ist durch die kostenlose Weltwahl zu Rundenbeginn ersetzt (E-067).

Die räumliche Verbindung ist weiter konkretisiert: gleicher Grundriss in beiden Welten, getrennte Räume außerhalb eines einzigen gemeinsamen Lagers für beide Geschäfte.

Auch die Orte der Stadtkarten spiegeln sich durch vergleichbare Funktionen, etwa Heiler und Hausarzt oder Krämer und kleiner Supermarkt. Die Gegenstücke stehen in der [Ideensammlung](docs/ideensammlung.md).

Die aktuelle Ausrichtung liegt auf Handwerksbetrieben mit einfachen Rezepten und wenig Mikromanagement. Produkte werden im Lager gesammelt, ein konkretes Exemplar wird für die Auslage gewählt und bleibt bei normalen Verkäufen erhalten. Preiswahl, verborgener Wert, Materialkosten und maximale Tagesverkäufe bestimmen den Erlös. Die Objektdefinitionen, Analyse und die Abrechnung der Einzelstücke stehen in [Handwerk und Herstellung](docs/handwerk-und-herstellung.md). Frühere Ladenpaare bleiben als Varianten erhalten.

Der Spieler wählt eine Welt, besucht ein Gebäude und beendet nach den Tagesgeschäften die Runde. Besondere Ereignisse erscheinen vor dem Tagesabschluss. Preise ansehen, einkaufen, Rohstoffe verkaufen und Gespräche führen gehören zum Händlerbesuch. Im eigenen Laden werden Waren und Verkaufspreise vorbereitet. Der Ablauf steht in [Spielablauf](docs/spielablauf.md).

Der [Wochenmarkt](docs/wochenmarkt.md) ist seit 0.10.0 spielbar. Die Miete, Standumsätze und Zahlungen für Aufträge werden im Geschäftsbuch getrennt ausgewiesen.

Für den aktuellen Entwurf sind keine laufenden Betriebskosten vorgesehen (Vorschlag I-067). Wareneinkäufe und die vorgesehene Miete eines eigenen Marktstands bleiben Ausgaben der gewählten Aktionen.

Das PDF ergänzt Berufe, Weiterbildung, Produktakzeptanz, Kundenerwartungen und weitere Optionen. Die Schuldenfristen sind inzwischen konkretisiert: Erster Gläubigerbesuch an Welttag 1, Rückkehr 365 Tage später an Tag 366. Die Varianten zu Startmagie, Tagesaktionen, Ereignissen und Ladenpaaren stehen im [PDF Abgleich](docs/pdf-abgleich.md); eine unveränderte Quellenkopie liegt in `docs/quellen/`.

**F-18** ist geklärt: ein Ortsbesuch pro Tag, Ereignis nach dem Beenden der Runde, Tagesabschluss zuletzt. **F-37** beschreibt Rezepte und Materialverbrauch; **F-25** den Transfer über das Lager. **F-26** hält die Vorfinanzierung in den Einkaufswährungen sowie den Prototypverkauf bei fehlendem Geld fest. Nachfrage- und Wertformeln, Qualität, drei Auslagenplätze, Preisperioden und Analyse sind für 0.3.0 in den [Handelsregeln](docs/handelsprototyp-0.3.md) festgelegt. Chaos und erste wirksame Ereignisse sind seit 0.4.0 umgesetzt. Dumping und erste Rohstoffreaktionen sind seit 0.5.0 umgesetzt. Seit 0.12.0 verändern Gewöhnung, Jahreszeiten und Konkurrenz das Geschäft. Für die weitere Abstimmung sammeln wir Rückmeldungen zu den vier Schwierigkeitsgraden. Weitere Fragen stehen in [Offene Fragen](docs/offene-fragen.md).
