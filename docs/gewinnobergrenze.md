# Wie weit reichen rein lokale Waren in der Fantasywelt?

Mit Omas Erbe in Version 0.8.0 sind vor Tag 366 **höchstens 2.526,309 Goldmark** aus rein lokalen Waren möglich. Diese Zahl ist bewusst großzügig. Die Rechnung schenkt dem Spieler sämtliche Rezepte und Lernstufen, die niedrigsten Einkaufspreise und 365 Öffnungstage ohne Zeitaufwand für Beschaffung oder Lernen.

Für die Forderung von **2.600 Goldmark** fehlen damit selbst im günstigsten Fall 73,691 Goldmark. Im Fantasyladen müssen Waren mit mindestens einem Bestandteil aus unserer Welt tatsächlich verkauft werden. Ein fremdes Schaufensterstück allein reicht nicht. Ein Stück kostet höchstens 200 Silbergroschen, wenn noch jemand kaufen soll. Die Lücke entspricht damit mindestens 37 verkauften Stücken mit fremdem Material. Ein einzelner dauerhaft ausgestellter Prototyp kann viele Verkäufe erzeugen.

## Rechnung wiederholen

Die Prüfdatei lässt sich vom Projektstamm mit Node.js ohne Zusatzpakete ausführen.

```powershell
node .\tools\qa_fantasy_bound.cjs
```

Der Test liest Waren, Rezepte, Preiszyklen, lokale Risikowerte und Kundengruppen aus `game_catalog.gd` und `chaos_rules.gd`. Er verwendet die Formeln aus `trade_rules.gd` und `market_rules.gd` im Stand `50417e8`. Bei Änderungen an Nachfrage, Rundung, Kosten, Kundengruppen, Anzahl der Ladenplätze, Erbe oder Einnahmequellen muss die Herleitung erneut geprüft werden.

## Alle Waren und Preisstufen

Für Küchenstuhl, Beistelltisch und Holztruhe gibt es je neun lokale Materialkombinationen. Beim Polsterstuhl sind es 27. Mit zehn Tischlerstufen entstehen 540 Fälle. Pro Fall prüft das Skript den Stückpreis in jedem Pfennigschritt von 1 bis zum größten Kundenbudget. Höhere Preise haben keine Käufer. Das ergibt **7.560.000 Prüfungen**. Ausgaben und Beiträge stehen im Test in Pfennig.

| Produkt | Obergrenze je Platz und Tag | Bei Preisen bis zum mittleren Kundenbudget |
| --- | ---: | ---: |
| Küchenstuhl | 214,80 S | 178,25 S |
| Beistelltisch | 217,10 S | 188,40 S |
| Holztruhe | 192,66 S | 192,66 S |
| Polsterstuhl | 274,50 S | 200,50 S |

Jeder Beitrag zählt den Umsatz abzüglich der geringstmöglichen Materialkosten je verkauftem Stück. Bei zusätzlicher Produktion stehen die Kosten am Verkaufstag an. Beim Verkauf des letzten Prototyps sind sie schon beim ursprünglichen Materialkauf angefallen. Für die Obergrenze werden sie in beiden Fällen genau einmal erfasst. Unverkaufte Exemplare kosten in der Rechnung nichts. Bereits bezahlte Rohstoffe zum halben Basispreis zurückzugeben kann bei Einkaufspreisen ab 90 % keinen Gewinn bringen. Vorfinanzierung, Teilverkäufe, Aufschläge, Dumping, Reihenfolge und negative Ereignisse können die Schranke nur senken. Ein Neugierbonus ist für rein lokale Produkte ausgeschlossen.

## Wie Kunden auf mehrere Angebote verteilt werden

Die Rechnung erlaubt beliebige Kopien, Qualitäten, Preise und auch preiswerte Lockangebote. Bei **mehr als 200,50 S** je Platz kommen nur die vermögendsten Kunden infrage. Der Test prüft dafür auch kleinere Stückzahlen bis zum Tageslimit. Für jede solche Überschreitung gilt Folgendes.

- Ein Stuhlplatz verkauft zwei oder drei Stücke. Bei zwei Stücken sind es höchstens 220,20 S. Die Attraktivität dieser Angebote liegt unter 2,22.
- Ein Tischplatz verkauft zwei Stücke. Seine Attraktivität liegt unter 1,55.
- Eine Truhe bleibt immer unter der Schwelle.

Küchenstühle und Polsterstühle teilen acht vermögende Interessenten. Das stärkste eigene Angebot bestimmt den Ladenanteil, danach teilen sich die eigenen Angebote diese Käufer. Bei einer stärksten Attraktivität bis 2,22 bekommt der Laden höchstens vier der acht Käufer. Zwei Plätze über der Schwelle können also nur je zwei Stück verkaufen.

Ein noch attraktiverer dritter Stuhl kann den Ladenanteil erhöhen, bindet aber selbst Käufer. Bei fünf oder sechs Käufern entfallen mindestens ein bzw. zwei auf diesen Platz. Ab sieben Käufern muss seine Attraktivität über 6,75 liegen. Damit erhält er bei sieben oder acht Käufern mindestens vier davon, denn `7 × 6,75 / (6,75 + 2 × 2,22) > 4`. Für die beiden anderen Plätze bleiben immer höchstens vier. Das gilt auch, wenn der stärkste Platz seine Käufer mangels Finanzierung oder wegen seines Tageslimits nicht bedienen kann. Sie wechseln dann nicht zu anderen Angeboten.

Bei den Tischen gibt es nur vier vermögende Interessenten. Bis zur Attraktivität 1,55 bekommt der Laden höchstens zwei davon. Ein stärkeres drittes Angebot würde von vier Interessenten mindestens einen binden. Zwei Tischplätze mit je zwei Verkäufen über der Schwelle sind damit ausgeschlossen.

Zwei starke Stuhlplätze erreichen zusammen höchstens `2 × 220,20 = 440,40 S`. Ein maximaler Stuhlplatz plus ein Platz an der Schwelle erlaubt bereits `274,50 + 200,50 = 475,00 S`. Somit deckt die folgende Summe auch alle Sortimente mit Kopien ab.

| Rechnung | Betrag |
| --- | ---: |
| Obergrenze für drei Plätze, 274,50 + 217,10 + 200,50 | 692,10 S |
| 365 Öffnungen, je 692,10 S | 252.616,50 S |
| Gutschrift für den geerbten Fantasy-Stuhl und die losen Rohstoffe, zweimal Fichte und Eisennägel zu je 90 % des Basispreises | 14,40 S |
| Höchstmöglicher lokaler Beitrag bei leerer Startkasse | **252.630,90 S = 2.526,309 GM** |

Die Gutschrift gleicht die rechnerischen Materialkosten der kostenlosen Erbstücke aus. Es gibt keine zusätzliche Auszahlung im Spiel.

## Mathematische Grundlage des Tests

Für eine Kundengruppe seien `N` die Interessenten, `x` die Attraktivität des betrachteten Angebots und `C` die Summe der Gewichte für Nichtkauf und Konkurrenz. Diese beträgt 2 für die beiden unteren Gruppen und 2,25 für die obere Gruppe. Bei Gewicht null gibt es keinen Käufer. Für `x > 0` sei `p = N × x / (C + x)`. Aufgerundet ist p eine obere Schranke nach dem Verfahren der größten Reste.

Ist ein anderes eigenes Angebot mit Gewicht `y ≥ x` für den Ladenanteil maßgeblich, erhält der betrachtete Platz vor der zweiten Rundung höchstens `(N × y / (C + y) + 1) × x / (x + y)`. Für `p ≥ 1` ist dies höchstens `(p × y + x) / (x + y) ≤ p`, für `p < 1` kleiner als 1. Die aufgerundete Schranke gilt daher auch mit stärkeren Lockangeboten.

Für die obere Kundengruppe verwendet der Test zwei engere Grenzen. Der Nichtkauf hat Gewicht 1, der Alltagsanbieter 0 und der Premiumanbieter 1,25. Für den Spielerladen zählt sein höchstes eigenes Gewicht.

- **Acht Interessenten, x kleiner als 1.** Ist x das stärkste eigene Angebot und der Ladenanteil größer als zwei, entfallen vor Rundung mindestens zwei auf Nichtkauf, drei auf den Premiumanbieter und zwei auf den Laden. Der letzte Käufer geht wegen des größeren Rests beim Nichtkauf nicht an den Laden. Für ein stärkeres anderes Angebot y gilt vor der zweiten Rundung `(8 × y / (2,25 + y) + 1) / (1 + y) ≤ 2`. Es bleiben höchstens zwei Kunden für x.
- **Vier Interessenten, x kleiner als 1,25.** Ist x das stärkste eigene Angebot und sein Anteil größer als eins, bekommen Nichtkauf, Premiumanbieter und Laden je eine ganze Zuteilung. Der Premiumanbieter hat den größeren Rest. Bei einem stärkeren Angebot y und höchstens zwei Ladenkunden erhält x höchstens einen davon. Für drei Ladenkunden muss y über 2,5 liegen. Zwischen 2,25 und 2,5 hat der Nichtkauf den größeren Rest als der Laden. Vier Ladenkunden erfordern y über 6,75. In beiden Fällen liegt der Anteil von x vor der letzten Rundung unter eins.

Das Skript rundet rechnerische Grenzfälle großzügig zugunsten des Spielers. Die Schranke sagt nichts darüber aus, welcher Spielverlauf den tatsächlich höchsten Kontostand erreicht.
