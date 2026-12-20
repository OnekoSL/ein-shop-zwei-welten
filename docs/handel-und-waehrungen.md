# Handel und Währungen

**Stand 20. Dezember 2026 · Version 0.12.0**

Beide Geschäfte teilen ein Lager. Ausgaben und Einnahmen bleiben nach Währung getrennt. Seit 0.12.0 kann der örtliche Wert eines importierten Möbels sinken, sobald es der Kundschaft vertraut wird. Den eigenen Verkaufspreis bestimmt weiterhin der Spieler.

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

Am gemieteten [Wochenmarktstand](wochenmarkt.md) lassen sich bis zu drei Lagerstücke ausstellen. Was am Abend übrig bleibt, kommt ins Lager zurück.

## Währungen und Untereinheiten

| Welt | Hauptwährung | Untereinheiten | Verhältnis innerhalb der Währung |
| --- | --- | --- | --- |
| Fantasywelt | Goldmark | Silbergroschen, Pfennig | 1 Goldmark = 100 Silbergroschen; 1 Silbergroschen = 100 Pfennig |
| Unsere Welt | Euro | Cent | 1 Euro = 100 Cent |

Aus den Untereinheiten ergibt sich: **1 Goldmark = 10.000 Pfennig.**

## Orientierung zwischen den Währungen

Die Untereinheiten beider Welten lassen sich der Größe nach vergleichen.

| Fantasywährung | Vergleich in Euro und Cent |
| --- | --- |
| 1 Pfennig | 1 Cent |
| 1 Silbergroschen | 1 Euro |
| 1 Goldmark | 100 Euro |

**Ein direkter Währungstausch ist nicht möglich.** Jede Welt bewertet ein Möbel nach ihren eigenen Regeln. Beim Abbau eines Importaufschlags begrenzt der Zahlenabstand der ursprünglichen Werte die Senkung. Aus dem Vergleich entsteht kein Wechselkurs.

## Indirekter Geldtransfer durch Warenhandel

**Bestätigt durch E-053:** Warenhandel ist die einzige Möglichkeit, Geldwerte zwischen den Währungen zu übertragen. Der Spieler bezahlt Materialien oder Waren in einer Währung und erzielt durch den Verkauf in der anderen Welt Einnahmen in deren Währung. Das funktioniert in beide Richtungen:

- Euro für Materialien oder Waren ausgeben und durch Verkäufe Silber beziehungsweise Fantasywährung erhalten.
- Fantasywährung für Materialien oder Waren ausgeben und durch Verkäufe Euro erhalten.

Im Küchenstuhlbeispiel werden für fünf zusätzliche Produkte 50 Euro und 50 Silber bezahlt und danach 200 Silber eingenommen. Der Verkaufsdurchlauf verändert die Geldbestände damit um **−50 Euro und +150 Silber**. So wird über die Ware Geldwert aus dem Eurobestand in den Silberbestand übertragen.

Der erreichbare Gegenwert hängt vom konkreten Handel ab: Materialkosten, Verkaufspreis, Nachfrage, Tageslimit und Vorfinanzierung bestimmen das Ergebnis. Daraus entsteht kein fester Umtauschkurs. Der Größenvergleich zwischen Pfennig und Cent bleibt eine Orientierung.

Direkter Geldtausch und jeder zusätzliche Mechanismus zur Übertragung zwischen den Währungen sind ausgeschlossen. Jeder solche Transfer muss über Warenhandel und dessen Regeln erfolgen.

## Warenpreise in beiden Welten

Jedes Produkt hat einen Wert in der Fantasywelt und einen Wert in unserer Welt. Qualität, örtlicher Rezeptwert und Materialherkunft bestimmen den Anfangswert. Ein [Einzelstück](herstellungs-kosten-verkaufsregeln.md) erhält außerdem einmalig 12 € oder 12 Silbergroschen. Hier begrenzt das höchste örtliche Käuferbudget der Möbelkategorie den Wert.

Beim Einkauf sieht der Spieler die Preise der besuchten Läden und kennt die Materialkosten. Bei einem bestehenden Angebot zeigt die Auslage weiterhin den gültigen Verkaufspreis, bis der Spieler die Änderung mit „Preis setzen“ bestätigt. Ohne Analyse sieht er den Produktwert nicht. Mit Analyse erhält er den Wert in Goldmark und Euro. Die Chaoswerte bleiben geheim.

### Tagesverkäufe und Erlös

**Verkaufsbedingung, E-056:** Ladenverkäufe finden nur beim Besuch des eigenen Ladens in der aktiven Welt statt. Während eines anderen Ortsbesuchs und in der inaktiven Welt gibt es keine Ladenverkaufsabrechnung, keinen damit verbundenen Materialkostenabzug und keinen Prototypverkauf wegen fehlender Finanzierung. Der eigene Wochenmarktstand wird separat geregelt.

Die [Nachfrage](nachfrage-und-konkurrenz.md) hängt vom gesetzten Preis, dem heutigen Produktwert und den Angeboten der [Konkurrenz](konkurrenz.md) ab. Die drei Kundengruppen unterscheiden sich in Kaufkraft und Vorlieben. Danach können [Chaosereignisse](chaoswert.md) und Stadtgeschehen die Nachfrage ändern.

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

Bis einschließlich 0.11.0 stand der Wert eines Möbels für jede Welt beim Bau fest. Auch wenn die Kundschaft das Stück längst kannte, blieb der gesamte Importaufschlag bestehen. Seit 0.12.0 zeigt die Analyse den aktuellen Wert und bei einer Änderung auch den Anfangswert. Bei auffälligen Importen kann sich der Abstand zwischen den Welten verringern (E-023).

Die folgenden Küchenstühle entstehen mit Tischlerstufe 1. Die Tage zählen jeweils in der Welt, in der die Kundschaft sich an das Angebot gewöhnt. Die erste Senkung gilt am Morgen nach dem dritten aufeinanderfolgenden Angebotstag.

| Materialien | Unsere Welt, anfangs → nach drei Tagen → dauerhaft | Fantasywelt, anfangs → nach drei Tagen → dauerhaft |
| --- | --- | --- |
| Kiefer und Runennägel | 60,00 € → 59,83 € → 58,00 € nach 36 Tagen | 35 S bleiben erhalten |
| Kiefer und Stahlnägel | 30,00 € bleiben erhalten | 37,50 S → 37,31 S → 36,00 S nach 24 Tagen |
| Kiefer und Eisennägel aus unserer Welt | 20,00 € bleiben erhalten | 25 S bleiben erhalten |

Der dritte Stuhl erhält zwar in der Fantasywelt je 5 S für Holz und Nägel aus unserer Welt. Die Kombination ist aber von Anfang an unauffällig. Es gibt keine Gewöhnung, die den Aufschlag verändern könnte. Auch heimische Möbel, der Qualitätsanteil und der Bonus für Einzelstücke behalten ihren Wert.

#### Berechnung in 0.12.0

1. Wie in den [Handelsregeln](handelsprototyp-0.3.md) zählt für jeden importierten Rohstoff seine Materialstufe. Bei einer Qualität von 10, 20, 30 oder 40 betragen die Aufschläge in der Fantasywelt 5, 10, 15 oder 20 S und in unserer Welt 0, 10, 20 oder 30 €. Qualität 35 zählt zur dritten Stufe.
2. Beide Welten berechnen ihren Anfangswert getrennt. Nur auf der Seite mit dem höheren Zahlenwert in Cent bzw. Pfennig kann die Gewöhnung den Wert senken. Ein anfangs günstigeres oder gleich teures Angebot bleibt unverändert. Es gibt keine Aufwertung auf der anderen Seite.
3. Die maximale Senkung ist der kleinste von drei Beträgen. Es gelten **10 % der örtlichen Importaufschläge**, der Abstand der ursprünglichen Zahlenwerte und der Abstand zum örtlichen Wert desselben Möbels ohne Importaufschläge. Bei Einzelstücken gilt die Budgetgrenze für beide örtlichen Werte. Der Einzelstückbonus ist kein Importaufschlag.
4. Die bisherige [Gewöhnung](chaoswert.md) bestimmt den erreichten Anteil der maximalen Senkung. Der Anteil entspricht den bereits abgebauten Risikopunkten geteilt durch den ursprünglichen Beitrag dieser Warenart in der Zielwelt. Bei einem ursprünglichen Beitrag von null entfällt die Senkung. Das Spiel berechnet den gesamten Abzug jedes Mal vom Anfangswert aus und rundet ihn kaufmännisch auf Cent bzw. Pfennig.

Bei Mischwaren zählt die gesamte Materialkombination. Hat die Ware in beiden Welten einen Risikobeitrag, kann sich die Kundschaft auf beiden Seiten an sie gewöhnen. Der Preisabstand kann dabei weder wachsen noch die Richtung wechseln. Auf einer Seite kann der Wert also trotz sinkendem Risiko unverändert bleiben. Einen sicheren Verkaufszeitpunkt verrät der Preisabstand allein nicht.

Die Berechnung verändert weder die Qualität noch den eingetragenen Verkaufspreis. Sie wirkt auf die Kaufentscheidung im Laden, die Zahlungsbereitschaft am Wochenmarktstand und den Wertvergleich für Dumping. Unveränderte Forderungen können deshalb mit der Zeit zu weniger Verkäufen führen. Das [Truhenbeispiel](nachfrage-und-konkurrenz.md) zeigt eine solche Schwelle.

Der [Regeltest](../tools/qa_values.gd) vergleicht für alle 8.800 Kombinationen aus Rezept, Materialien und Tischlerstufe die Anfangswerte mit der früheren Formel und simuliert volle Gewöhnung in beiden Welten. Im Katalog von 0.12.0 sinkt bei 5.500 Kombinationen der Wert in unserer Welt, bei 1.285 der Wert in der Fantasywelt. Für 2.015 Kombinationen bleiben beide Werte unverändert.

### Folgen des Warenangebots

Das Angebot von Risikowaren erhöht Chaos in der betroffenen Welt, wenn Waren zu merkwürdig sind oder andere Waren wertlos machen (E-024). Bereits das Angebot ist ein Auslöser; tatsächliche Verkäufe sind bisher keine Voraussetzung. Die wirtschaftliche Entwertung anderer Waren ist damit eine bestätigte Chaosursache. Beispiele und offene Berechnungsregeln stehen in [Chaoswert](chaoswert.md).

### Soziale Folgen der Preiswahl

Ein Ladenpreis gilt als Dumping, wenn er mindestens 20 % unter dem heutigen örtlichen Produktwert oder unter den lokalen Vergleichskosten liegt (E-086 bis E-088). Für importierte Zutaten zählen beim Kostenvergleich ähnliche örtliche Materialien. Die tatsächlichen Produktionskosten bleiben in ihren ursprünglichen Währungen. Wiederholte Dumpingangebote können die benötigten lokalen Rohstoffe verteuern. Nach jeweils drei fairen Öffnungstagen mit Angeboten erholt sich das [Händleransehen](reputation-und-gespraeche.md) schrittweise.

## Geerbter Warenbestand und Schulden

In 0.8.0 startet der Spieler mit zwei Küchenstühlen, Holz und Nägeln für zwei weitere sowie leeren Kassen (E-094). Omas Brief nennt ihre letzten Preise. Den [Startbestand](testsortiment-und-startbestand.md) erhalten alle Schwierigkeitsstufen. Die [Forderungen](spielstart-und-geschichte.md) werden vor Spielbeginn in Euro und Goldmark angezeigt und gespeichert.

Am ersten Tag jeder Welt melden sich die örtlichen Gläubiger nach den Tagesgeschäften. Beim Betreten von Tag 366 ziehen sie vor jeder Handlung die geschuldete Summe aus der jeweiligen Kasse ein. Bei unzureichendem Guthaben geht der Laden samt Auslage verloren, das Geld bleibt erhalten. Eine frühere Zahlung, Teilzahlung oder Zahlung aus der jeweils anderen Kasse ist ausgeschlossen.

Nach der Abrechnung gibt es dort keine weiteren Umsätze. Der gemeinsame Lagerbestand und das Restgeld beider Währungen stehen für den Handel in der anderen Welt weiter zur Verfügung. Beim Verkauf von Waren mit gemischten Materialkosten kann die Produktion weiterhin beide Kassen belasten (E-049). Die [Spielenden](spielenden.md) regeln den freiwilligen Teilerfolg nach der ersten Zahlung.

### Betriebskosten im aktuellen Entwurf

**Entwurfsrichtung, I-067:** Keine zusätzlichen laufenden Betriebskosten für das Geschäft. Wareneinkäufe und die vorgesehene Miete für einen eigenen Marktstand bleiben aktionsbezogene Ausgaben. Die durch E-040 bestätigten Materialkosten je berechnetem Verkauf werden in der Erlösformel abgezogen; sie gehören zur Herstellungskalkulation.

Grundlagen: I-050 bis I-055, I-058 und I-059 in der [Ideensammlung](ideensammlung.md) sowie E-014 bis E-019, E-022 und E-023 in den [Entscheidungen](entscheidungen.md). Weitere Fragen stehen zentral in [Offene Fragen](offene-fragen.md).
