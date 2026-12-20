# Nachfrage und reagierende Konkurrenz

**Stand 20. Dezember 2026 · Version 0.12.0**

Wer seinen Preis unverändert lässt, kann heute weniger verkaufen als gestern. Seit 0.12.0 berücksichtigt die Nachfrage den durch [Gewöhnung](handel-und-waehrungen.md#preisdifferenz-als-hinweis-auf-gewöhnung) veränderten Produktwert und die aktuellen Preise der beiden [konkurrierenden Tischlereien](konkurrenz.md). Die drei Kundengruppen und die Grundformeln aus den [Handelsregeln 0.3.0](handelsprototyp-0.3.md) bleiben erhalten.

Erst nach der Nachfrageberechnung greifen Tageslimit und Finanzierung. Materialkosten werden vor den Verkaufseinnahmen in ihren ursprünglichen Währungen bezahlt. Geldwerte können ausschließlich über Warenhandel zwischen den Währungen übertragen werden.

## Drei Kundengruppen

Für den ersten Test werden Kunden als Gruppen berechnet. Jede Gruppe besitzt je Welt und Produktkategorie eine Zahl aktueller Kaufinteressenten, ein Kaufbudget und Gewichtungen für Produkteigenschaften. Die Anzahl der Kaufinteressenten beschreibt den Bedarf an diesem Tag; sie ist nicht die gesamte Bevölkerung.

| Gruppe | Vorgeschlagene Schwerpunkte |
| --- | --- |
| Unterschicht | Enges Kaufbudget; Preis und grundlegender Nutzen wiegen stark. |
| Mittelschicht | Größeres Budget; Preis, Qualität und Haltbarkeit werden gegeneinander abgewogen. |
| Oberschicht | Hohes Budget; Qualität, besondere Eigenschaften und gegebenenfalls Prestige wiegen stärker. Der Preis bleibt relevant. |

Diese Gewichtungen sind Spielparameter. Keine Gruppe kauft automatisch, nur weil sie sich eine Ware leisten könnte. Auch wohlhabende Kunden benötigen einen Anlass und ein attraktives Angebot. Besondere oder magische Eigenschaften können je Zielwelt nützlich, uninteressant oder abschreckend sein.

## Ablauf der Nachfrageberechnung

Die Nachfrage für den eigenen Laden wird nur in Runden mit einem Besuch dieses Ladens in der aktiven Welt zur Verkaufsabrechnung verwendet (E-056). Bei anderen Ortsbesuchen ist der eigene Laden kein verfügbares Verkaufsangebot in der Kundenverteilung. Der Laden der inaktiven Welt verkauft ebenfalls nicht.

1. Wie viele Kunden jeder Gruppe suchen heute beispielsweise einen Stuhl?
2. Welche Angebote liegen innerhalb ihres Kaufbudgets? Für die Konkurrenz zählt der tatsächlich angebotene Preis einschließlich eines möglichen Tagesrabatts.
3. Wie attraktiv ist jedes Angebot im Verhältnis zum heutigen Produktwert? Die erste Gruppe gewichtet einen günstigen Preis besonders stark, die dritte berücksichtigt die Qualität zusätzlich.
4. Wie viele Interessenten kaufen im eigenen Laden, bei der Konkurrenz oder gar nicht? Mehrere gewöhnliche Stuhlvarianten teilen sich dieselbe Kundschaft. Einzelstücke werden gesondert beurteilt.
5. Wie ändern Chaosereignis und anschließend Stadtgeschehen die Nachfrage? Sie darf weiterhin über dem Tageslimit liegen.
6. Wie viele zusätzliche Produkte lassen sich finanzieren? Es gilt `Verkäufe = min(Nachfrage, Tageslimit, finanzierbare Anzahl)`. Bei Nachfrage und fehlendem Geld für ein einziges zusätzliches Stück wird der Prototyp selbst verkauft. Einzelstücke können nur einmal verkauft werden.

Die Qualität der Spielerprodukte entsteht aus Materialien und Fähigkeiten der Spielfigur (E-054). Sie fließt in den Produktwert ein und beeinflusst damit die Bewertung des Angebots; die Preisentscheidung erfolgt auf Grundlage dieser Produkteigenschaften. Die Qualität selbst wird nicht durch den gesetzten Verkaufspreis verändert.

Ein am Abend erreichter Gewöhnungsschritt gilt erst ab dem nächsten aktiven Welttag. Für alle Kaufentscheidungen des laufenden Tages gilt der heute analysierbare Wert. Der geheime Weltchaoswert führt zu keinem weiteren pauschalen Wertabzug.

Bei gleichen Angeboten und Ereignissen ist die Nachfrage reproduzierbar. Die Platzreihenfolge steuert das Produktionsbudget. Nicht erfüllte Käufe entfallen. Sämtliche Einnahmen folgen nach der Finanzierung aller Plätze.

## Truhenbeispiel

Eine Holztruhe aus Buche und Edelstahlnägeln hat bei Tischlerstufe 1 die Qualität 30. In der Fantasywelt steigt ihr Anfangswert durch die beiden Importe von 75 S auf 105 S. Bei voller Gewöhnung sinkt der Wert auf 102 S. Ohne Konkurrenzrabatt, Nachfrageereignis oder weiteres Truhenangebot ergeben sich die folgenden Zahlen.

| Örtlicher Wert | Eigener Preis | Interessenten |
| ---: | ---: | ---: |
| 105 S | 139,99 S | 2 |
| 102 S | 139,99 S | 1 |
| 102 S | 136,00 S | 1 |
| 102 S | 135,99 S | 2 |

Ein Pfennig entscheidet hier über den zweiten Käufer, weil die Nachfrage auf ganze Personen verteilt wird. Diese Schwelle gilt für genau diese Truhe und Marktlage. [Der Regeltest](../tools/qa_values.gd) rechnet alle vier Fälle nach.

## Warum ein niedrigerer Preis nicht immer mehr Verkäufe bringt

Im bestätigten Küchenstuhlbeispiel beträgt die Nachfrage bei 40 Silber sechs und das Tageslimit fünf. Bei ausreichendem Geld werden fünf Stühle verkauft.

**Berechneter Testfall in 0.3.0:** Eine Preissenkung auf 25 Silber erzeugt zehn Kaufinteressenten; wegen desselben Tageslimits bleiben trotzdem nur fünf Verkäufe möglich. Die Verkaufsgutschrift sänke von 200 auf 125 Silber bei gleichen Materialkosten. Die Preissenkung würde zusätzliche Nachfrage erzeugen, aber den tatsächlichen Absatz nicht erhöhen.

Preisoptimierung bedeutet deshalb, Kaufinteresse, verfügbare Produktionsmenge und Finanzierung gemeinsam zu betrachten.

## Wie andere Geschäfte reagieren

An [Rabatttagen](konkurrenz.md#rabatttage) zählt der günstigere Konkurrenzpreis sowohl in der Ansicht als auch in der Berechnung. Ein Rabatt gilt nur für die betroffene Kategorie in der aktiven Welt. Er kann die Verteilung der Interessenten verändern, selbst wenn alle eigenen Preise gleich geblieben sind.

Die Materialhändler reagieren gesondert auf Dumping. Dazu zählen Preise von mindestens 20 % unter dem heutigen örtlichen Produktwert oder unter den lokalen Vergleichskosten. Ab der zweiten Warnung verteuern sich die benötigten örtlichen Rohstoffe schrittweise um 10 Prozentpunkte bis zu einem Aufschlag von 50 %. Einzelheiten und Erholung erläutert [Reputation und Gespräche](reputation-und-gespraeche.md).

### Weitere Vorschläge

| Veränderung durch den Spieler | Mögliche Reaktion der Konkurrenz |
| --- | --- |
| Vergleichbare Ware wird deutlich günstiger angeboten. | Preis prüfen und gegebenenfalls senken, soweit die eigenen Kosten es erlauben. |
| Der Spieler gewinnt Kunden mit höherer Qualität. | Eine bessere Variante entwickeln oder sich auf günstigere Kundenangebote konzentrieren. |
| Eine neue Warenart verändert den bisherigen Bedarf. | Ein passendes Produkt entwickeln oder auf ein anderes Sortiment ausweichen. |
| Auffällige Waren lösen Misstrauen aus. | Vertraute lokale Waren hervorheben und Vertrauen als Verkaufsargument nutzen. |

Die Anpassung erfolgt mit Verzögerung. Für neue Konkurrenzwaren werden zunächst vorbereitete Rezepte und Materialvarianten verwendet. Welche Waren ein Geschäft entwickeln darf, welche Kosten und Dauer entstehen und ob Materialien der anderen Welt erreichbar sind, bleiben offen. Die Konkurrenz erhält damit keine automatisch bestätigte Fähigkeit zum Weltenwechsel oder zu fremder Magie.

**Vorschlag zum Zeitpunkt:** Markt und Konkurrenzangebote zu Tagesbeginn sowie die nach den Tagesgeschäften verbleibenden Spielerangebote bilden die Grundlage der Nachfrage. Konkurrenzreaktionen aus der Auswertung werden frühestens am nächsten aktiven Tag dieser Welt wirksam. Die inaktive Welt entwickelt sich nicht weiter. Der endgültige Zusammenhang mit Tagesereignissen bleibt bei F-27 zu klären.

## Chaos als Veränderung der Marktbedingungen

Das Angebot merkwürdiger Waren und die Entwertung anderer Waren sind bereits bestätigte Chaosursachen, auch ohne Verkäufe. Die Marktreaktion darf diesen Auslöser nicht auf tatsächlichen Absatz beschränken.

Neugier kann die Nachfrage nach noch ungewöhnlichen Waren erhöhen. Gerüchte, Misstrauen und Untersuchungen können Käufer fernhalten. Die [Chaosregeln](chaoswert.md) beschreiben die Auslöser und die Rundung für die einzelnen Angebote.

Produktauffälligkeit, Gewöhnung, Reputation und Weltchaos bleiben getrennte Größen. Ein guter Ruf bei Händlern ist noch kein bestätigter Vertrauensbonus bei Kunden. Die Konkurrenz kann wirtschaftlich reagieren, während Gespräche und Ereignisse die gesellschaftlichen Folgen zeigen. Chaoswerte und interne Gewichtungen werden dem Spieler nicht angezeigt.

## Umgesetzter Test und weitere Ausarbeitung

0.3.0 umfasst drei Kundengruppen, die Kategorien Stühle einschließlich Polsterstuhl, Tische und Truhen sowie zwei feste Konkurrenten je Welt. Bedarf, Kaufbudgets und Formeln sind als Testbalance festgelegt; Zahlen und Rechenproben stehen in [Handelsregeln 0.3.0](handelsprototyp-0.3.md).

Weitere Konkurrenzreaktionen und neue Konkurrenzwaren bleiben offen. Eine vollständige Haushalts- oder Lieferkettensimulation ist weiterhin keine Voraussetzung.

Grundlagen: [Herstellung und Verkauf mit Kostenrechnung](herstellungs-kosten-verkaufsregeln.md), [Handel und Währungen](handel-und-waehrungen.md), [Chaoswert](chaoswert.md), [Reputation und Gespräche](reputation-und-gespraeche.md) und [Roadmap](roadmap.md). Offene Entscheidungen gehören zu F-26, F-31, F-36 und F-38 in [Offene Fragen](offene-fragen.md).
