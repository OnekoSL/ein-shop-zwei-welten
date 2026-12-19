# Handel und Währungen

**Stand:** 19. Dezember 2026 (0.8.0)  
**Status:** Gemeinsames Lager, eigene Währungen, Auslagenwechsel aus dem Lager, Vorfinanzierung in ursprünglichen Einkaufswährungen und Prototypverkauf bei fehlender Finanzierung bestätigt (E-049 bis E-052). Version 0.7.1 ergänzt den Rohstoffverkauf mit 50 % Abschlag (E-093). Nachfrage- und Wertformeln des ersten Tests sind in [Handelsregeln 0.3.0](handelsprototyp-0.3.md) festgelegt.

Das [Küchenstuhlbeispiel](herstellungs-kosten-verkaufsregeln.md) bestätigt Materialkosten von 10 Euro und 10 Silber je zusätzlichem Produkt, vollständigen Kostenabzug vor den Einnahmen und eine durch beide Geldbestände begrenzte Verkaufszahl (E-049). Diese Regel ersetzt die frühere eigene Euro-Kostenbasis aus E-048.

## Einkäufe und gemeinsames Lager

Alle Waren, die der Spieler einkauft, landen im gemeinsamen Lager. Das gilt für Einkäufe in anderen Läden und auf dem Wochenmarkt in beiden Welten. Beide eigenen Geschäfte nutzen diesen einen Lagerbestand.

Auch alle gebauten Produkte kommen ins gemeinsame Lager. Ein Rezept nennt Materialarten ohne Mengenangaben, etwa Stuhl = Holz + Nägel. Holzart und Nägelart verändern die Eigenschaften des fertigen Stuhls. Der Spieler wählt anschließend ein konkretes Exemplar für die Auslage (E-038). Siehe [Handwerk und Herstellung](handwerk-und-herstellung.md).

### Rohstoffe verkaufen

**Bestätigt durch E-093.** Der Spieler kann Rohstoffe mit 50 % Abschlag verkaufen.

**Testregel in 0.7.1.** Nur der ursprüngliche Materialhändler nimmt unverbaute Rohstoffe aus dem gemeinsamen Lager an. Er zahlt je Posten die Hälfte des festen Basispreises in der ursprünglichen Einkaufswährung. Wochenpreise, Händleraufschläge und der tatsächlich gezahlte Einkaufspreis verändern die Auszahlung nicht. Der Verkauf gehört zum laufenden Händlerbesuch und verbraucht keinen zusätzlichen Tag. Der eigene Laden bleibt an diesem Tag geschlossen.

Sobald ein Rohstoff im Lager liegt, zeigt der Händler den Rückkaufpreis an. Über die Mengenwahl lässt sich die Auszahlung vor dem Verkauf prüfen. Mit „Verkaufen“ wird die gewählte Menge aus dem Lager entfernt und der Erlös sofort gutgeschrieben.

Ein Posten Kiefernholz hat einen Basispreis von 5 €. Für zwei Posten zahlt das Sägewerk unserer Welt insgesamt 5 €. Damit lassen sich bei einem späteren Besuch beim Schmied beispielsweise Eisennägel zum Startpreis von 3 € kaufen. Wer Fichtenholz im Sägewerk der Fantasywelt verkauft, erhält bei einem Basispreis von 4 Silbergroschen je Posten 2 Silbergroschen. Die Währungen bleiben getrennt.

### Bestückung der eigenen Geschäfte

Der Spieler wählt einen **konkreten Prototyp** aus dem Lager, verschiebt ihn in die Auslage und setzt den Verkaufspreis. Der Prototyp bestimmt Materialkosten, Qualität, Wert und Chaoseinfluss des Angebots. Er wird nicht zugleich im Lager gezählt. Verkäufe zusätzlicher Produkte lassen ihn erhalten; bei fehlender Finanzierung für ein weiteres Produkt wird er selbst verkauft und das Angebot endet (E-049 bis E-052).

Die normalen Tagesverkäufe werden berechnet; der Lagerbestand ist dafür keine Stückzahlgrenze. Nachfrage, Tageslimit und vorab verfügbares Geld begrenzen die Anzahl. Beide Geschäfte teilen weiterhin das Lager. Dasselbe Exemplar kann nicht gleichzeitig in beiden Auslagen stehen. Für die gleiche Variante in beiden Läden werden zwei separate Prototypen gebaut und jeweils ausgestellt (E-058). Einzelstücke aus einmaligen Wochenmarkt-Materialien werden tatsächlich einmal verkauft und aus Besitz und Angebot entfernt (E-043).

Rücknahme und Wechsel erfolgen immer über das Lager: Auslage → gemeinsames Lager → Auslage. Die Auslage lässt sich nur beim Besuch des eigenen Ladens in der aktiven Welt bearbeiten; innerhalb dieses Besuchs sind beliebige Verschiebungen möglich. Für einen Transfer zwischen Welten muss das Exemplar zunächst im Ausgangsladen zurückgenommen und in einer späteren Runde im Zielladen ausgestellt werden (E-057).

### Magische Lagerkapazität

Das Lager ist magisch und hat praktisch unbegrenzt Platz. Es kann mehrere gebaute Exemplare enthalten, etwa drei Stühle mit unterschiedlichen Materialien. Normale Tagesverkäufe verbrauchen das ausgewählte Ausstellungsstück nicht. Materialbeschaffung für neue Exemplare bleibt von dieser Verkaufsberechnung getrennt.

Damit sind Einkauf ins Lager und Bestückung beider Geschäfte geklärt. Wer das Lager betreten darf und wie Waren für einen eigenen Marktstand bereitgestellt werden, bleibt bei F-25 und F-28 offen.

## Währungen und Untereinheiten

| Welt | Hauptwährung | Untereinheiten | Verhältnis innerhalb der Währung |
| --- | --- | --- | --- |
| Fantasywelt | Goldmark | Silbergroschen, Pfennig | 1 Goldmark = 100 Silbergroschen; 1 Silbergroschen = 100 Pfennig |
| Unsere Welt | Euro | Cent | 1 Euro = 100 Cent |

Aus den Untereinheiten ergibt sich: **1 Goldmark = 10.000 Pfennig.**

## Orientierung zwischen den Währungen

Ein Pfennig entspricht einem Cent als Orientierung. Daraus ergibt sich folgender Größenvergleich:

| Fantasywährung | Vergleich in Euro und Cent |
| --- | --- |
| 1 Pfennig | 1 Cent |
| 1 Silbergroschen | 1 Euro |
| 1 Goldmark | 100 Euro |

**Ein direkter Währungstausch ist nicht möglich.** Der Größenvergleich dient ausschließlich der Orientierung und legt keine Warenpreise fest.

## Indirekter Geldtransfer durch Warenhandel

**Bestätigt durch E-053:** Warenhandel ist die einzige Möglichkeit, Geldwerte zwischen den Währungen zu übertragen. Der Spieler bezahlt Materialien oder Waren in einer Währung und erzielt durch den Verkauf in der anderen Welt Einnahmen in deren Währung. Das funktioniert in beide Richtungen:

- Euro für Materialien oder Waren ausgeben und durch Verkäufe Silber beziehungsweise Fantasywährung erhalten.
- Fantasywährung für Materialien oder Waren ausgeben und durch Verkäufe Euro erhalten.

Im Küchenstuhlbeispiel werden für fünf zusätzliche Produkte 50 Euro und 50 Silber bezahlt und danach 200 Silber eingenommen. Der Verkaufsdurchlauf verändert die Geldbestände damit um **−50 Euro und +150 Silber**. So wird über die Ware Geldwert aus dem Eurobestand in den Silberbestand übertragen.

Der erreichbare Gegenwert hängt vom konkreten Handel ab: Materialkosten, Verkaufspreis, Nachfrage, Tageslimit und Vorfinanzierung bestimmen das Ergebnis. Daraus entsteht kein fester Umtauschkurs. Der Größenvergleich zwischen Pfennig und Cent bleibt eine Orientierung.

Direkter Geldtausch und jeder zusätzliche Mechanismus zur Übertragung zwischen den Währungen sind ausgeschlossen. Jeder solche Transfer muss über Warenhandel und dessen Regeln erfolgen.

## Warenpreise in beiden Welten

Jedes Produkt hat einen Wert in der Fantasywelt und einen Wert in unserer Welt. Dieser Wert entsteht aus Qualität und Chaoseinfluss (E-041). Er ergibt sich nicht durch Umrechnung anhand des Größenvergleichs zwischen Pfennig und Cent. Der eigene Verkaufspreis wird unabhängig davon vom Spieler gesetzt.

Beim Einkauf sieht der Spieler die Preise der besuchten Läden und kennt die Materialkosten. Bei einem bestehenden Angebot zeigt die Auslage weiterhin den gültigen Verkaufspreis, bis der Spieler die Änderung mit „Preis setzen“ bestätigt. Ohne Analyse sieht er den Produktwert nicht. Mit Analyse erhält er den Wert in Goldmark und Euro. Die Chaoswerte bleiben geheim.

### Tagesverkäufe und Erlös

**Verkaufsbedingung, E-056:** Ladenverkäufe finden nur beim Besuch des eigenen Ladens in der aktiven Welt statt. Während eines anderen Ortsbesuchs und in der inaktiven Welt gibt es keine Ladenverkaufsabrechnung, keinen damit verbundenen Materialkostenabzug und keinen Prototypverkauf wegen fehlender Finanzierung. Der eigene Wochenmarktstand wird separat geregelt.

Der [Entwurf für Nachfrage und Konkurrenz](nachfrage-und-konkurrenz.md) ergänzt die preisabhängige Nachfrage um Kundengruppen mit unterschiedlicher Kaufkraft, gemeinsame Kaufinteressen und Angebote anderer Geschäfte. Anpassungen und neue Waren der Konkurrenz sowie Marktfolgen von Chaos sind als Richtung aufgenommen (I-086 bis I-089); der erste Test mit drei Kundengruppen, festen Konkurrenten und deterministischer Nachfrage ist für 0.3.0 bestätigt. Die Konkurrenz bleibt im Test unverändert. [Chaosereignisse](chaoswert.md) beeinflussen die Nachfrage vor der Verkaufsabrechnung. Die Ausarbeitung gehört zu F-26 und F-38.

Die preisabhängige Nachfrage wird zunächst ohne Tageslimit geschätzt. Im Küchenstuhlbeispiel könnten zum Preis von 40 Silber sechs Stühle verkauft werden. Das Tageslimit von fünf und die vorab finanzierbare Anzahl begrenzen die tatsächlichen zusätzlichen Verkäufe (E-049).

**Zusätzliche Verkäufe = min(Nachfrage, Tageslimit, finanzierbare Anzahl)**

Das Tageslimit bleibt umgekehrt proportional zur Qualität (E-045). Rezeptabhängige Mengenbasis, Qualitätsskala, Rundung und Nachfrageformel sind für 0.3.0 festgelegt. So können Masse und hochwertige Waren weiterhin unterschiedliche Handelsweisen bilden.

Die Materialkosten werden in den ursprünglichen Einkaufswährungen bezahlt. Ihre Höhe folgt den gültigen Materialpreisen (E-061): Für den Küchenstuhl sind bei unveränderten Beispielpreisen je zusätzlichem Verkauf 10 Euro und 10 Silber nötig, obwohl der Preis 40 Silber beträgt. Der frühere Materialkauf des Prototyps wird nicht rückwirkend neu berechnet; seine Qualität bleibt erhalten.

Mehrere Angebote werden nach Ladenplätzen aus dem gemeinsamen Anfangsbudget finanziert. Erst werden die Produktionskosten aller Plätze abgezogen, danach sämtliche Einnahmen gutgeschrieben. Einnahmen früherer Plätze, auch aus Prototypverkäufen, finanzieren keine späteren Plätze derselben Runde (E-059 und E-062).

**Geldänderung durch Ladenverkäufe je Währung = Verkaufsgutschrift je Währung − Materialabzug je Währung**

Der Tagesbericht zeigt seit 0.7.1 die Stückpreise der Angebote und die gesamte Tagesänderung je Währung. Diese entspricht dem Endbestand abzüglich des Anfangsbestands und erfasst auch Einkäufe und Rohstoffverkäufe. Die Abrechnung mit den Gläubigern an Welttag 366 erfolgt getrennt vom letzten regulären Tagesbericht.

Die ältere Formel `Verkäufe × (Preis − Materialkosten)` gilt als Zusammenfassung, wenn alle betreffenden Beträge in derselben Währung vorliegen. Bei gemischten Kosten werden Euro- und Fantasykasse getrennt ausgewiesen. E-049 ersetzt die eigene Euro-Kostenbasis aus E-048. Direkter Währungstausch bleibt ausgeschlossen; indirekter Geldtransfer erfolgt ausschließlich über Warenhandel (E-053).

Der Prototyp ist durch den ersten Materialkauf bereits bezahlt. Zusätzliche Verkäufe verursachen automatisch Materialkosten, ohne manuellen Lagerverbrauch oder Nachfüllpflicht. Ist beim Prüfen seines Ladenplatzes kein zusätzliches Produkt finanzierbar und besteht Nachfrage, wird der Prototyp selbst ohne erneuten Kostenabzug verkauft und das Angebot endet (E-051 und E-060). Nach einer noch finanzierbaren Teilmenge bleibt er in derselben Runde erhalten (E-052).

**Einzelstücke, E-043 und E-044:** Einmalige Marktmaterialien werden im gebauten Einzelstück gebunden. Das Produkt wird einmal verkauft und aus Besitz sowie Angebot entfernt. Dabei wird der volle Preis ohne erneuten Materialkostenabzug gutgeschrieben. Derselbe Zahlungsweg gilt für den Prototypverkauf bei fehlender Finanzierung.

Bei null Nachfrage bleibt der Prototyp auch ohne Produktionsgeld stehen; dieser Platz verbraucht kein Budget und erzeugt keine Einnahmen (E-060). Im Test ist jeder Materialhändler die eindeutige Preisquelle; Wochenpreise werden ab Welttag 8 bei der Weltwahl aktualisiert. Die vollständigen Beispielrechnungen stehen in [Herstellung und Verkauf mit Kostenrechnung](herstellungs-kosten-verkaufsregeln.md).

### Preisdifferenz als Hinweis auf Gewöhnung

Die Preisdifferenz derselben Ware zwischen beiden Welten ist ein wichtiger Indikator für die Gewöhnung an sie. **Mit zunehmender Gewöhnung wird der Preisunterschied kleiner** (E-023). Der Spieler kann die Entwicklung anhand der Preise beobachten und daraus eigene Schlüsse ziehen.

Für den Vergleich steht die bereits festgelegte Orientierung zwischen Pfennig und Cent zur Verfügung. Die Warenpreise bleiben eigenständig je Welt; ein direkter Währungstausch bleibt ausgeschlossen. Welche Preise sich verändern und wie die Preisdifferenz genau verglichen wird, ist noch offen.

Damit ist ein indirekter Hinweis für F-17 geklärt. Wie Gewöhnung entsteht und das Chaosrisiko beeinflusst, bleibt bei F-31 offen; konkrete Preisformeln bei F-26. Ein fester Preisabstand für einen geeigneten Verkaufszeitpunkt ist noch nicht festgelegt.

### Folgen des Warenangebots

Das Angebot von Risikowaren erhöht Chaos in der betroffenen Welt, wenn Waren zu merkwürdig sind oder andere Waren wertlos machen (E-024). Bereits das Angebot ist ein Auslöser; tatsächliche Verkäufe sind bisher keine Voraussetzung. Die wirtschaftliche Entwertung anderer Waren ist damit eine bestätigte Chaosursache. Beispiele und offene Berechnungsregeln stehen in [Chaoswert](chaoswert.md).

### Soziale Folgen der Preiswahl

Wiederholte Dumpingpreise verschlechtern das Ansehen bei Händlern (E-022). Seit E-086 bis E-088 gilt: mindestens 20 % unter örtlichem Produktwert oder unter lokalen Vergleichskosten der Herstellung. Für importierte Materialien werden vergleichbare lokale Materialien bewertet; es entsteht kein Wechselkurs und die tatsächlichen Produktionskosten bleiben in ihren ursprünglichen Währungen. Händler erhöhen zuerst die Preise der benötigten lokalen Rohstoffe. Diese Reaktion ist in 0.5.0 mit Testwerten umgesetzt. Erholung und spätere Eskalation bleiben bei F-36 offen. Siehe [Reputation und Gespräche](reputation-und-gespraeche.md).

## Geerbter Warenbestand und Schulden

In 0.8.0 startet der Spieler mit zwei Küchenstühlen, Holz und Nägeln für zwei weitere sowie leeren Kassen (E-094). Omas Brief nennt ihre letzten Preise. Den [Startbestand](testsortiment-und-startbestand.md) erhalten alle Schwierigkeitsstufen. Die [Forderungen](spielstart-und-geschichte.md) werden vor Spielbeginn in Euro und Goldmark angezeigt und gespeichert.

Am ersten Tag jeder Welt melden sich die örtlichen Gläubiger nach den Tagesgeschäften. Beim Betreten von Tag 366 ziehen sie vor jeder Handlung die geschuldete Summe aus der jeweiligen Kasse ein. Bei unzureichendem Guthaben geht der Laden samt Auslage verloren, das Geld bleibt erhalten. Eine frühere Zahlung, Teilzahlung oder Zahlung aus der jeweils anderen Kasse ist ausgeschlossen.

Nach der Abrechnung gibt es dort keine weiteren Umsätze. Der gemeinsame Lagerbestand und das Restgeld beider Währungen stehen für den Handel in der anderen Welt weiter zur Verfügung. Beim Verkauf von Waren mit gemischten Materialkosten kann die Produktion weiterhin beide Kassen belasten (E-049). Die [Spielenden](spielenden.md) regeln den freiwilligen Teilerfolg nach der ersten Zahlung.

### Betriebskosten im aktuellen Entwurf

**Entwurfsrichtung, I-067:** Keine zusätzlichen laufenden Betriebskosten für das Geschäft. Wareneinkäufe und die vorgesehene Miete für einen eigenen Marktstand bleiben aktionsbezogene Ausgaben. Die durch E-040 bestätigten Materialkosten je berechnetem Verkauf werden in der Erlösformel abgezogen; sie gehören zur Herstellungskalkulation.

Grundlagen: I-050 bis I-055, I-058 und I-059 in der [Ideensammlung](ideensammlung.md) sowie E-014 bis E-019, E-022 und E-023 in den [Entscheidungen](entscheidungen.md). Weitere Fragen stehen zentral in [Offene Fragen](offene-fragen.md).
