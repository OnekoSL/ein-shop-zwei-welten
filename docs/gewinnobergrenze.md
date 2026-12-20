# Wie weit reichen rein lokale Waren in der Fantasywelt?

**Stand 0.10.0 vom 20. Dezember 2026.** Vor Tag 366 kann die Fantasykasse mit heimischen Rohstoffen höchstens **2.526,309 Goldmark (GM)** enthalten. Heimisch heißt hier, dass die im Fantasyladen verkauften Möbel nur Materialien aus der Fantasywelt enthalten. Dazu gehören auch Drachenholz, Mithrilbeschläge, Phönixseide und Sternenkristall. Die Rechnung berücksichtigt den Wochenmarkt, alle drei Standplätze und verhandelte Aufträge.

Die Obergrenze ist bewusst großzügig. Die Rechnung schenkt dem Spieler sämtliche Rezepte und Lernstufen, die niedrigsten Einkaufspreise und 365 Tage, die er ohne Beschaffungs- oder Lernaufwand für Laden oder Markt einsetzen kann.

Für die Forderung von **2.600 Goldmark** fehlen damit selbst im günstigsten Fall 73,691 Goldmark. Im Fantasyladen müssen Waren mit mindestens einem Bestandteil aus unserer Welt tatsächlich verkauft werden. Ein fremdes Schaufensterstück allein reicht nicht. Ein Stück kostet höchstens 200 Silbergroschen, wenn noch jemand kaufen soll. Die Lücke entspricht damit mindestens 37 verkauften Stücken mit fremdem Material. Ein einzelner dauerhaft ausgestellter Prototyp kann viele Verkäufe erzeugen.

## Sieben gespielte Partien

[qa_balance.gd](../tools/qa_balance.gd) spielt die drei Schwierigkeitsstufen jeweils mit und ohne Markt. Eine siebte Partie prüft auf Schwer, wie weit heimische Rohstoffe mit drei belegten Standplätzen reichen. Jede Partie beginnt mit Omas Erbe und leeren Kassen. Sie umfasst je 365 reguläre Tage in beiden Welten und beide Gläubigerabrechnungen. Der Zufallsstartwert 1010 macht die Läufe vergleichbar.

| Stufe | Rohstoffe | Wochenmarkt | Beide Summen erstmals vorhanden | Euro vor Zahlung | GM vor Zahlung | Ende |
| --- | --- | --- | ---: | ---: | ---: | --- |
| Leicht | heimisch | ohne | Tag 302 | 25.062,40 | 145,6800 | Gut |
| Leicht | heimisch | mit | Tag 276 | 27.377,80 | 161,4820 | Gut |
| Normal | heimisch | ohne | Tag 276 | 106.494,20 | 815,6200 | Gut |
| Normal | heimisch | mit | Tag 268 | 110.495,00 | 843,6860 | Gut |
| Schwer | gemischt | ohne | Tag 361 | 263.879,94 | 2.636,0196 | Gut |
| Schwer | gemischt | mit | Tag 360 | 265.686,07 | 2.640,8462 | Gut |
| Schwer | heimisch | mit | nie | 202.579,60 | 1.612,8360 | Teilerfolg |

Der Test prüft die Deckung, sobald beide Welten denselben Tag abgeschlossen haben. An Tag 366 wird zuerst in unserer Welt abgerechnet. In der Kontrollpartie kann der Spieler dort bleiben. Er setzt die Reise bis zur erfolglosen zweiten Abrechnung fort.

**Handelsweise.** Auf Leicht genügt der Küchenstuhl. Normal nutzt drei heimische Produkte zu den ermittelten Analysewerten. Auf Schwer werden in der erfolgreichen Strategie Materialien beider Welten kombiniert. Nach dem Aufbau sind auf Leicht und Normal fünf, auf Schwer sechs Ladenöffnungen pro voller Woche vorgesehen. Die Marktpartien verwenden zwei Tage für Vorratskäufe, die Kontrollpartie einen zusätzlichen für Stoff.

Ab Tag 35 mietet der Spieler in jeder Welt an allen 48 verbleibenden Markttagen einen Stand. Er handelt pro Welt 47 Aufträge aus und liefert die bestellten Möbel am Folgetag. Je nach Kundenwunsch und bekannten Rezepten werden Küchenstuhl, Beistelltisch oder Holztruhe bestellt. Auf Leicht kennt der Spieler hier nur den Küchenstuhl. Auf Normal und Schwer liefert er in den Referenzpartien insgesamt 32 Küchenstühle, 31 Beistelltische und 31 Holztruhen. Aus einem weiteren Posten exotischer Beschläge und heimischem Holz fertigt er jeweils ein Einzelstück für den nächsten Markt. Der erste Stand bringt zunächst nur einen Auftrag. Für Standverkäufe setzt das Testskript jeweils den höchsten vom Kunden akzeptierten Preis an. Am letzten Markt an Tag 364 wird der letzte Stuhl verkauft. Ein neuer Auftrag entfällt. Die Kontrollpartie ergänzt bei jedem Standverkauf zwei Polsterstühle. Das ergibt über beide Welten 282 Standverkäufe und 94 erfüllte Aufträge.

Die sechs erfolgreichen Partien belegen die Spielbarkeit der gewählten Strategien für diesen Zufallsstart. Sie sagen wenig darüber aus, ob Spieler die passenden Verkaufspreise im ersten Durchlauf selbst finden. Die Kontrollpartie ist ein Beispiel. Die allgemeine Aussage über die Grenze auf Schwer folgt aus der nachstehenden Rechnung.

## Wie empfindlich ist das Ergebnis gegenüber dem Standpreis?

Eine getrennte Probe spielt jede Marktstrategie mit den Zufallsstartwerten 101, 202, 303, 404 und 505 jeweils zweimal. Der Spieler lernt Analyse bei einem ohnehin vorgesehenen Besuch der Fantasybibliothek und untersucht jeden Stuhl für den Markt im eigenen Laden. Er setzt entweder den sichtbaren Produktwert oder diesen Wert zuzüglich 10 % an. Beide Varianten verzichten auf die Kenntnis der Preisgrenze des Kunden.

| Stufe | Standpreis in % des Analysewerts | Gutes Ende | Euro vor Zahlung | GM vor Zahlung | Unverkauft von 94 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Leicht | 100 % | 5/5 | 27.016,20–27.018,20 | 158,5990–158,6190 | 0 |
| Leicht | 110 % | 5/5 | 26.268,00–26.333,80 | 152,6005–153,1320 | 31–32 |
| Normal | 100 % | 5/5 | 109.910,20–109.912,20 | 839,1290–839,1490 | 0 |
| Normal | 110 % | 5/5 | 108.697,60–108.803,00 | 829,6475–830,4760 | 31–32 |
| Schwer | 100 % | 5/5 | 265.101,27–265.103,27 | 2.636,2892–2.636,3092 | 0 |
| Schwer | 110 % | 5/5 | 263.888,67–263.994,07 | 2.626,8077–2.627,6362 | 31–32 |

Die Spannen zeigen Minimum und Maximum der fünf Partien je Variante. Bei einem Aufschlag von 10 % blieb rund jeder dritte Stuhl unverkauft. Der Test lässt diese Exemplare im gemeinsamen Lager, bietet sie kein zweites Mal an und kontrolliert ihren Verbleib unmittelbar nach dem Markttag und nach dem Laden des Endstands. Alle 468 unverkauften Stücke blieben erhalten. Es gab keine Neustarts.

**Einordnung.** Die höheren Standpreise senkten in diesen Partien das verfügbare Geld. Auf Schwer lagen beide Beträge mit dem Analysewert erstmals an Tag 360 bereit, mit dem Aufschlag an Tag 361. Der kleinste Puffer für die Fantasyforderung betrug dann 26,8077 GM. Die 30 Partien verwenden feste Ladenpreise, gezielte Materialkäufe und rechtzeitig gelieferte Aufträge. Auf Schwer nutzen sie Importware im Laden. Am Stand werden in allen Stufen ausschließlich heimische Stücke angeboten. Andere Wochenpläne, importierte Standware, verpasste Aufträge oder unpassende Ladenpreise können zu anderen Ergebnissen führen. Aus diesen fünf Zufallsstarts je Variante lässt sich keine typische Gewinnquote für Spieler ableiten.

## Prüfungen wiederholen

Die Befehle laufen vom Projektstamm aus. Die Rechnung benötigt Node.js ohne Zusatzpakete. Für die Spieltests muss das Godot-Projekt bereits importiert sein.

```powershell
node .\tools\qa_fantasy_bound.cjs
$godot = (Resolve-Path .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe).Path
$test = (Resolve-Path .\tools\qa_balance.gd).Path
$ausgabe = Join-Path (Get-Location) 'build\qa\balance-0.10.0'
# Sieben Referenzpartien
& $godot --headless --path game --script $test -- $ausgabe
# 30 zusätzliche Partien mit zwei Standpreisen und fünf Zufallsstarts
& $godot --headless --path game --script $test -- $ausgabe --sensitivity
```

Der Spieltest nutzt reguläre Spielaktionen. Er prüft beide Kassen nach jedem Tag und gleicht vor der Abrechnung das Geschäftsbuch ab. Gewöhnliche Tage bleiben im Arbeitsspeicher. An ausgewählten Markttagen, bei der ersten Lieferung, am letzten Spieltag und bei beiden Abrechnungen speichert er über den regulären Speicherdienst in einem eigenen Testverzeichnis. Jeder Aufruf legt ein eigenes Verzeichnis mit `report.json` an. Beim Aufruf mit `--sensitivity` enthält der Abschnitt `sensitivity` zusätzlich die Erfolgszahlen und Spannen in Cent und Pfennig. Am 20. Dezember 2026 bestanden in den Referenzpartien 120 Prüfungen über 5.110 Tageszüge und in der Sensitivitätsprobe 546 Prüfungen über 21.900 Tageszüge.

Das Skript [qa_fantasy_bound.cjs](../tools/qa_fantasy_bound.cjs) liest Waren, Rezepte, Preiszyklen, lokale Risikowerte, Kundengruppen, Marktgrenzen und Schuldenwerte aus den Godot-Skripten. Es bildet die Rechenregeln aus `trade_rules.gd` und `market_rules.gd` nach. Die Beschränkung auf einen Ortsbesuch, die Anzahl der Plätze, die einmalige Auftragsannahme und die Trennung von Einzelstücken und Dauerangeboten sind Voraussetzungen der Herleitung. Änderungen an diesen Regeln oder neue Einnahmequellen erfordern eine erneute Prüfung.

## Reguläre Waren und Preisstufen

Für Küchenstuhl, Beistelltisch und Holztruhe gibt es je neun lokale Materialkombinationen. Beim Polsterstuhl sind es 27. Mit zehn Tischlerstufen entstehen 540 Fälle. Pro Fall prüft das Skript den Stückpreis in jedem Pfennigschritt von 1 bis zum größten Kundenbudget. Höhere Preise haben keine Käufer. Das ergibt **7.560.000 Prüfungen**. Ausgaben und Beiträge stehen im Test in Pfennig.

| Produkt | Obergrenze je Platz und Tag | Bei Preisen bis zum mittleren Kundenbudget |
| --- | ---: | ---: |
| Küchenstuhl | 214,80 S | 178,25 S |
| Beistelltisch | 217,10 S | 188,40 S |
| Holztruhe | 192,66 S | 192,66 S |
| Polsterstuhl | 274,50 S | 200,50 S |

Jeder Beitrag zählt den Umsatz abzüglich der geringstmöglichen Materialkosten je verkauftem Stück. Bei zusätzlicher Produktion stehen die Kosten am Verkaufstag an. Beim Verkauf des letzten Prototyps sind sie schon beim ursprünglichen Materialkauf angefallen. Für die Obergrenze werden sie in beiden Fällen genau einmal erfasst. Unverkaufte Exemplare kosten in der Rechnung nichts. Bereits bezahlte Rohstoffe zum halben Basispreis zurückzugeben kann bei Einkaufspreisen ab 90 % keinen Gewinn bringen. Vorfinanzierung, Teilverkäufe, Aufschläge, Dumping, Reihenfolge und negative Ereignisse können die Schranke nur senken. Ein Neugierbonus ist für rein lokale Produkte ausgeschlossen.

## Einzelstücke im Laden

Mit den vier zusätzlichen heimischen Marktmaterialien kommen **86 weitere Materialkombinationen** hinzu. Mindestens eine Zutat ist exotisch. Jeder daraus gebaute Gegenstand belegt einen Auslagenplatz, hat eigene Sammlernachfrage und kann genau einmal verkauft werden. Er lockt keine zusätzlichen Käufer zu regulären Angeboten.

Selbst bei maximaler Qualität, Wertbonus und geschenkten Zutaten erhält der Spieler höchstens das größte Kundenbudget von **200 Silbergroschen (S)**. Jede dieser Kombinationen bleibt deshalb unter der nachfolgend verwendeten Schwelle von 200,50 S pro Platz. Für diese Einzelstücke genügt die Prüfung des Budgets für jede Kategorie.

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

## Was ein Markttag höchstens beiträgt

Ein Marktbesuch beansprucht den Tag. Der Laden bleibt geschlossen. An einem Stand können höchstens drei vorhandene Exemplare je einmal verkauft werden. Die Vorliebe des Kunden kann den akzeptierten Stückpreis um 20 % anheben. In der Fantasywelt bleibt er auf 200 S begrenzt. Die Rechnung erlaubt für alle drei Exemplare diesen Höchstpreis und schenkt dem Spieler die Materialkosten.

| Bestandteil des Markttags | Obergrenze |
| --- | ---: |
| Drei Standverkäufe zu je 200 S | 600 S |
| Ein vollständig ausgehandelter Auftrag | 72 S |
| Standmiete | −40 S |
| Beitrag eines Markttags | **632 S** |

Die Rechnung ordnet den gesamten Auftrag dem Tag der Annahme zu. Der Vorschuss von 18 S und die Restzahlung von 54 S zählen zusammen einmal. Dadurch sind auch Lieferungen an Tagen mit vollem Ladenumsatz und behaltene Vorschüsse bei versäumten Fristen abgedeckt. Am letzten Markt erlaubt die Rechnung sogar einen zusätzlichen Auftrag, für den im Spiel die Frist fehlt. Ohne gemieteten Stand gibt es keine neuen Aufträge oder Standverkäufe.

Bei `m` Marktbesuchen ergibt das in Silbergroschen höchstens `(365 − m) × 692,10 + m × 632 + 14,40`. Das Skript prüft alle 53 Möglichkeiten von 0 bis 52 Besuchen. Die größte Schranke liegt bei **2.526,309 GM**. Wer alle 52 Märkte besucht, erreicht rechnerisch höchstens **2.495,057 GM**. Die Beispielpartien mit Markt erzielen trotzdem höhere Einnahmen als die Vergleichspartien. In ihrem Wochenplan ersetzen die Marktbesuche überwiegend Bibliothekstage. Die Obergrenze vergleicht dagegen jeden Besuch mit einem rechnerisch optimalen Öffnungstag.

Die Rechnung deckt sogar Standstücke und Aufträge mit fremden Materialien ab, weil sie alle ihre Zutaten verschenkt. Einnahmen aus unserer Welt bleiben in Euro. Ausgaben dort in Fantasywährung können nur Guthaben kosten. Ein guter Ausgang auf Schwer erfordert deshalb Verkäufe mit fremdem Material im Fantasyladen.

## Mathematische Grundlage des Tests

Für eine Kundengruppe seien `N` die Interessenten, `x` die Attraktivität des betrachteten Angebots und `C` die Summe der Gewichte für Nichtkauf und Konkurrenz. Diese beträgt 2 für die beiden unteren Gruppen und 2,25 für die obere Gruppe. Bei Gewicht null gibt es keinen Käufer. Für `x > 0` sei `p = N × x / (C + x)`. Aufgerundet ist p eine obere Schranke nach dem Verfahren der größten Reste.

Ist ein anderes eigenes Angebot mit Gewicht `y ≥ x` für den Ladenanteil maßgeblich, erhält der betrachtete Platz vor der zweiten Rundung höchstens `(N × y / (C + y) + 1) × x / (x + y)`. Für `p ≥ 1` ist dies höchstens `(p × y + x) / (x + y) ≤ p`, für `p < 1` kleiner als 1. Die aufgerundete Schranke gilt daher auch mit stärkeren Lockangeboten.

Für die obere Kundengruppe verwendet der Test zwei engere Grenzen. Der Nichtkauf hat Gewicht 1, der Alltagsanbieter 0 und der Premiumanbieter 1,25. Für den Spielerladen zählt sein höchstes eigenes Gewicht.

- **Acht Interessenten, x kleiner als 1.** Ist x das stärkste eigene Angebot und der Ladenanteil größer als zwei, entfallen vor Rundung mindestens zwei auf Nichtkauf, drei auf den Premiumanbieter und zwei auf den Laden. Der letzte Käufer geht wegen des größeren Rests beim Nichtkauf nicht an den Laden. Für ein stärkeres anderes Angebot y gilt vor der zweiten Rundung `(8 × y / (2,25 + y) + 1) / (1 + y) ≤ 2`. Es bleiben höchstens zwei Kunden für x.
- **Vier Interessenten, x kleiner als 1,25.** Ist x das stärkste eigene Angebot und sein Anteil größer als eins, bekommen Nichtkauf, Premiumanbieter und Laden je eine ganze Zuteilung. Der Premiumanbieter hat den größeren Rest. Bei einem stärkeren Angebot y und höchstens zwei Ladenkunden erhält x höchstens einen davon. Für drei Ladenkunden muss y über 2,5 liegen. Zwischen 2,25 und 2,5 hat der Nichtkauf den größeren Rest als der Laden. Vier Ladenkunden erfordern y über 6,75. In beiden Fällen liegt der Anteil von x vor der letzten Rundung unter eins.

Das Skript rundet rechnerische Grenzfälle großzügig zugunsten des Spielers. Die Schranke sagt nichts darüber aus, welcher Spielverlauf den tatsächlich höchsten Kontostand erreicht.
