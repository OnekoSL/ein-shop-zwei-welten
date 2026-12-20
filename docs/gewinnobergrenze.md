# Wie weit reichen rein lokale Waren in der Fantasywelt?

**Stand 0.11.0 vom 20. Dezember 2026.** Vor Tag 366 kann die Fantasykasse mit heimischen Rohstoffen höchstens **2.583,349 Goldmark (GM)** enthalten. Heimisch heißt hier, dass die im Fantasyladen verkauften Möbel nur Materialien aus der Fantasywelt enthalten. Dazu gehören auch Drachenholz, Mithrilbeschläge, Phönixseide und Sternenkristall. Die Rechnung berücksichtigt den Wochenmarkt, alle drei Standplätze, verhandelte Aufträge, Stammgäste und Stadtereignisse.

Die Obergrenze ist bewusst großzügig. Die Rechnung schenkt dem Spieler sämtliche Rezepte und Lernstufen, die niedrigsten Einkaufspreise und 365 Tage, die er ohne Beschaffungs- oder Lernaufwand für Laden oder Markt einsetzen kann.

Für die Forderung von **2.600 Goldmark** fehlen damit selbst im günstigsten Fall 16,651 Goldmark. Im Fantasyladen müssen Waren mit mindestens einem Bestandteil aus unserer Welt tatsächlich verkauft werden. Ein fremdes Schaufensterstück allein reicht nicht. Ein Stück kostet höchstens 200 Silbergroschen, wenn noch jemand kaufen soll. Die Lücke entspricht damit mindestens neun verkauften Stücken mit fremdem Material. Ein einzelner dauerhaft ausgestellter Prototyp kann viele Verkäufe erzeugen.

## Zehn Referenzpartien

[qa_balance.gd](../tools/qa_balance.gd) spielt die drei Schwierigkeitsstufen jeweils ohne Markt, mit Markt sowie mit Markt und allen persönlichen Aufträgen. Die zehnte Partie prüft auf Schwer, wie weit heimische Rohstoffe mit drei belegten Standplätzen reichen. Jede Partie beginnt mit Omas Erbe und leeren Kassen. Sie umfasst je 365 reguläre Tage in beiden Welten und beide Gläubigerabrechnungen. Der Zufallsstartwert 1010 macht die Läufe vergleichbar.

| Stufe | Rohstoffe | Zusätzliche Aktivitäten | Beide Summen erstmals vorhanden | Euro vor Zahlung | GM vor Zahlung | Ende |
| --- | --- | --- | ---: | ---: | ---: | --- |
| Leicht | heimisch | keine | Tag 301 | 25.049,80 | 145,8400 | Gut |
| Leicht | heimisch | Markt | Tag 275 | 27.412,30 | 161,5100 | Gut |
| Leicht | heimisch | Markt und Stammgäste | Tag 268 | 27.878,50 | 165,2900 | Gut |
| Normal | heimisch | keine | Tag 276 | 106.494,20 | 815,6200 | Gut |
| Normal | heimisch | Markt | Tag 268 | 110.495,00 | 843,6860 | Gut |
| Normal | heimisch | Markt und Stammgäste | Tag 267 | 110.961,20 | 847,4660 | Gut |
| Schwer | gemischt | keine | Tag 363 | 262.608,51 | 2.623,0097 | Gut |
| Schwer | gemischt | Markt | Tag 361 | 264.038,28 | 2.631,1962 | Gut |
| Schwer | gemischt | Markt und Stammgäste | Tag 362 | 263.629,39 | 2.626,1264 | Gut |
| Schwer | heimisch | Markt | nie | 201.489,60 | 1.608,5190 | Teilerfolg |

Der Test prüft die Deckung, sobald beide Welten denselben Tag abgeschlossen haben. An Tag 366 wird zuerst in unserer Welt abgerechnet. In der Kontrollpartie kann der Spieler dort bleiben. Er setzt die Reise bis zur erfolglosen zweiten Abrechnung fort.

**Handelsweise.** Auf Leicht genügt der Küchenstuhl. Normal nutzt drei heimische Produkte zu den ermittelten Analysewerten. Auf Schwer werden in der erfolgreichen Strategie Materialien beider Welten kombiniert. Nach dem Aufbau sind auf Leicht und Normal fünf, auf Schwer sechs Ladenöffnungen pro voller Woche vorgesehen. Die Marktpartien verwenden zwei Tage für Vorratskäufe, die Kontrollpartie einen zusätzlichen für Stoff.

Ab Tag 35 mietet der Spieler in jeder Welt an allen 48 verbleibenden Markttagen einen Stand. Er handelt pro Welt 47 Aufträge aus und liefert die bestellten Möbel am Folgetag. Je nach Kundenwunsch und bekannten Rezepten werden Küchenstuhl, Beistelltisch oder Holztruhe bestellt. Auf Leicht kennt der Spieler hier nur den Küchenstuhl. Auf Normal und Schwer liefert er in den Referenzpartien insgesamt 32 Küchenstühle, 31 Beistelltische und 31 Holztruhen. Aus einem weiteren Posten exotischer Beschläge und heimischem Holz fertigt er jeweils ein Einzelstück für den nächsten Markt. Der erste Stand bringt zunächst nur einen Auftrag. Für Standverkäufe setzt das Testskript jeweils den höchsten vom Kunden akzeptierten Preis an. Am letzten Markt an Tag 364 wird der letzte Stuhl verkauft. Ein neuer Auftrag entfällt. Die Kontrollpartie ergänzt bei jedem Standverkauf zwei Polsterstühle. Das ergibt über beide Welten 282 Standverkäufe und 94 erfüllte Aufträge.

In den Partien mit Stammgästen erledigt der Spieler nach dem ersten Markt alle 18 Kapitel im eigenen Laden. Er wählt die freie Holzwahl und kauft bei den ohnehin geplanten Besuchen genug Holz und Nägel für die zusätzlichen Möbel. Auf Schwer kennt er auch das Polsterstuhlrezept. Ein zusätzlicher Besuch beim Schneider kostet dort einen Öffnungstag. Deshalb kann der komplette Auftragsweg trotz seiner Einnahmen am Ende weniger Geld bringen. Die Wochenmarktaufträge bleiben davon unabhängig.

Jede Partie enthält 26 zufällige Stadtereignisse pro Welt. Der Test hält am Wochenplan fest, auch wenn er auf die Nachrichten mit einem anderen Besuch reagieren könnte. Der unterschiedliche Warenmix erklärt, warum Normal teilweise früher beide Beträge erreicht als Leicht.

Die neun erfolgreichen Partien belegen die Spielbarkeit der gewählten Strategien für diesen Zufallsstart. Sie sagen wenig darüber aus, ob Spieler die passenden Verkaufspreise im ersten Durchlauf selbst finden. Die Kontrollpartie ist ein Beispiel. Die allgemeine Aussage über die Grenze auf Schwer folgt aus der nachstehenden Rechnung.

## Wie empfindlich ist das Ergebnis gegenüber dem Standpreis?

Eine getrennte Probe spielt jede Marktstrategie mit den Zufallsstartwerten 101, 202, 303, 404 und 505 jeweils viermal. Beide Standpreise werden mit und ohne die 18 persönlichen Aufträge geprüft. Der Spieler lernt Analyse bei einem ohnehin vorgesehenen Besuch der Fantasybibliothek und untersucht jeden Stuhl für den Markt im eigenen Laden. Er setzt entweder den sichtbaren Produktwert oder diesen Wert zuzüglich 10 % an. Beide Varianten verzichten auf die Kenntnis der Preisgrenze des Kunden.

| Stufe | Standpreis in % des Analysewerts | Stammgäste | Gutes Ende | Euro vor Zahlung | GM vor Zahlung | Unverkauft von 94 |
| --- | ---: | --- | ---: | ---: | ---: | ---: |
| Leicht | 100 % | ohne | 5/5 | 26.971,20–27.016,90 | 158,2490–158,8870 | 0 |
| Leicht | 100 % | mit | 5/5 | 27.437,40–27.483,10 | 162,0290–162,6670 | 0 |
| Leicht | 110 % | ohne | 5/5 | 26.223,00–26.322,80 | 152,7620–153,2640 | 31–32 |
| Leicht | 110 % | mit | 5/5 | 26.689,20–26.789,00 | 156,5420–157,0440 | 31–32 |
| Normal | 100 % | ohne | 5/5 | 109.910,20–109.912,20 | 839,1290–839,1490 | 0 |
| Normal | 100 % | mit | 5/5 | 110.376,40–110.378,40 | 842,9090–842,9290 | 0 |
| Normal | 110 % | ohne | 5/5 | 108.697,60–108.803,00 | 829,6475–830,4760 | 31–32 |
| Normal | 110 % | mit | 5/5 | 109.163,80–109.269,20 | 833,4275–834,2560 | 31–32 |
| Schwer | 100 % | ohne | 5/5 | 263.751,53–263.884,26 | 2.619,6397–2.626,0296 | 0 |
| Schwer | 100 % | mit | 5/5 | 263.342,64–263.475,37 | 2.614,5699–2.620,9598 | 0 |
| Schwer | 110 % | ohne | 5/5 | 262.538,93–262.707,87 | 2.610,9667–2.617,3566 | 31–32 |
| Schwer | 110 % | mit | 5/5 | 262.130,04–262.298,98 | 2.605,8969–2.612,2868 | 31–32 |

Die Spannen zeigen Minimum und Maximum der fünf Partien je Variante. Bei einem Aufschlag von 10 % blieb rund jeder dritte Stuhl unverkauft. Der Test lässt diese Exemplare im gemeinsamen Lager, bietet sie kein zweites Mal an und kontrolliert ihren Verbleib unmittelbar nach dem Markttag und nach dem Laden des Endstands. Alle 936 unverkauften Stücke blieben erhalten. Es gab keine Neustarts.

**Einordnung.** Die höheren Standpreise senkten in diesen Partien das verfügbare Geld. Auf Schwer lagen beide Beträge mit dem Analysewert erstmals an Tag 362 oder 363 bereit. Mit Aufschlag und Stammgästen gelang dies zweimal erst an Tag 365. Im knappsten Fall blieben **5,8969 GM** übrig. Die 60 Partien verwenden feste Ladenpreise, gezielte Materialkäufe und rechtzeitig gelieferte Aufträge. Auf Schwer nutzen sie Importware im Laden. Am Stand werden in allen Stufen ausschließlich heimische Stücke angeboten. Andere Wochenpläne, importierte Standware, verpasste Aufträge oder unpassende Ladenpreise können zu anderen Ergebnissen führen. Aus diesen fünf Zufallsstarts je Variante lässt sich keine typische Gewinnquote für Spieler ableiten.

## Prüfungen wiederholen

Die Befehle laufen vom Projektstamm aus. Die Rechnung benötigt Node.js ohne Zusatzpakete. Für die Spieltests muss das Godot-Projekt bereits importiert sein.

```powershell
node .\tools\qa_fantasy_bound.cjs
$godot = (Resolve-Path .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe).Path
$test = (Resolve-Path .\tools\qa_balance.gd).Path
$ausgabe = Join-Path (Get-Location) 'build\qa\balance-0.11.0'
# Zehn Referenzpartien
& $godot --headless --path game --script $test -- $ausgabe
# 60 zusätzliche Partien mit zwei Standpreisen und fünf Zufallsstarts
& $godot --headless --path game --script $test -- $ausgabe --sensitivity
```

Der Spieltest nutzt reguläre Spielaktionen. Er prüft beide Kassen nach jedem Tag und gleicht vor der Abrechnung das Geschäftsbuch ab. Gewöhnliche Tage bleiben im Arbeitsspeicher. An ausgewählten Markttagen, bei der ersten Lieferung, am letzten Spieltag und bei beiden Abrechnungen speichert er über den regulären Speicherdienst in einem eigenen Testverzeichnis. Jeder Aufruf legt ein eigenes Verzeichnis mit `report.json` an. Beim Aufruf mit `--sensitivity` enthält der Abschnitt `sensitivity` zusätzlich die Erfolgszahlen und Spannen in Cent und Pfennig. Am 20. Dezember 2026 bestanden in den Referenzpartien 181 Prüfungen über 7.300 Tageszüge und in der Sensitivitätsprobe 1.152 Prüfungen über 43.800 Tageszüge.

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
| Drei Stammgäste mit je drei erfüllten Holzwünschen, 3 × (36 + 54 + 78) | 504,00 S |
| 26 Stadtereignisse, jedes mit einem zusätzlichen Käufer zum höchsten Budget | 5.200,00 S |
| Höchstmöglicher lokaler Beitrag bei leerer Startkasse | **258.334,90 S = 2.583,349 GM** |

Die Gutschrift gleicht die rechnerischen Materialkosten der kostenlosen Erbstücke aus. Es gibt keine zusätzliche Auszahlung im Spiel.

Für die Stammgäste rechnet der Test mit dem höchsten Preis je Kapitel und schenkt sämtliche Materialien. Ein abgeschlossenes Kapitel zahlt kein zweites Mal. Jedes Stadtereignis verändert erst nach der normalen Verteilung die Nachfrage auf höchstens einem passenden Platz um eine Person. Ein Angebot ohne Interessenten bleibt unverkäuflich. Pro 14 örtlichen Tagen findet ein Ereignis zwischen dem sechsten und zwölften Tag statt. Damit gibt es in 365 Tagen genau 26 Chancen. Die Obergrenze behandelt auch negative Ereignisse, geschlossene Tage und bereits erreichte Produktionslimits wie einen zusätzlichen Verkauf zu 200 S ohne Kosten.

## Was ein Markttag höchstens beiträgt

Ein Marktbesuch beansprucht den Tag. Der Laden bleibt geschlossen. An einem Stand können höchstens drei vorhandene Exemplare je einmal verkauft werden. Die Vorliebe des Kunden kann den akzeptierten Stückpreis um 20 % anheben. In der Fantasywelt bleibt er auf 200 S begrenzt. Die Rechnung erlaubt für alle drei Exemplare diesen Höchstpreis und schenkt dem Spieler die Materialkosten.

| Bestandteil des Markttags | Obergrenze |
| --- | ---: |
| Drei Standverkäufe zu je 200 S | 600 S |
| Ein vollständig ausgehandelter Auftrag | 72 S |
| Standmiete | −40 S |
| Beitrag eines Markttags | **632 S** |

Die Rechnung ordnet den gesamten Auftrag dem Tag der Annahme zu. Der Vorschuss von 18 S und die Restzahlung von 54 S zählen zusammen einmal. Dadurch sind auch Lieferungen an Tagen mit vollem Ladenumsatz und behaltene Vorschüsse bei versäumten Fristen abgedeckt. Am letzten Markt erlaubt die Rechnung sogar einen zusätzlichen Auftrag, für den im Spiel die Frist fehlt. Ohne gemieteten Stand gibt es keine neuen Aufträge oder Standverkäufe.

Bei `m` Marktbesuchen ergibt das in Silbergroschen höchstens `(365 − m) × 692,10 + m × 632 + 14,40 + 504 + 5.200`. Das Skript prüft alle 53 Möglichkeiten von 0 bis 52 Besuchen. Die größte Schranke liegt bei **2.583,349 GM**. Wer alle 52 Märkte besucht, erreicht rechnerisch höchstens **2.552,097 GM**. Die Partien mit Wochenmarkt können trotzdem höhere Einnahmen als die Vergleichspartien erzielen. In ihrem Wochenplan ersetzen die Marktbesuche überwiegend Bibliothekstage. Die Obergrenze vergleicht dagegen jeden Besuch mit einem rechnerisch optimalen Öffnungstag.

Die Rechnung deckt sogar Standstücke und Aufträge mit fremden Materialien ab, weil sie alle ihre Zutaten verschenkt. Einnahmen aus unserer Welt bleiben in Euro. Ausgaben dort in Fantasywährung können nur Guthaben kosten. Ein guter Ausgang auf Schwer erfordert deshalb Verkäufe mit fremdem Material im Fantasyladen.

## Mathematische Grundlage des Tests

Für eine Kundengruppe seien `N` die Interessenten, `x` die Attraktivität des betrachteten Angebots und `C` die Summe der Gewichte für Nichtkauf und Konkurrenz. Diese beträgt 2 für die beiden unteren Gruppen und 2,25 für die obere Gruppe. Bei Gewicht null gibt es keinen Käufer. Für `x > 0` sei `p = N × x / (C + x)`. Aufgerundet ist p eine obere Schranke nach dem Verfahren der größten Reste.

Ist ein anderes eigenes Angebot mit Gewicht `y ≥ x` für den Ladenanteil maßgeblich, erhält der betrachtete Platz vor der zweiten Rundung höchstens `(N × y / (C + y) + 1) × x / (x + y)`. Für `p ≥ 1` ist dies höchstens `(p × y + x) / (x + y) ≤ p`, für `p < 1` kleiner als 1. Die aufgerundete Schranke gilt daher auch mit stärkeren Lockangeboten.

Für die obere Kundengruppe verwendet der Test zwei engere Grenzen. Der Nichtkauf hat Gewicht 1, der Alltagsanbieter 0 und der Premiumanbieter 1,25. Für den Spielerladen zählt sein höchstes eigenes Gewicht.

- **Acht Interessenten, x kleiner als 1.** Ist x das stärkste eigene Angebot und der Ladenanteil größer als zwei, entfallen vor Rundung mindestens zwei auf Nichtkauf, drei auf den Premiumanbieter und zwei auf den Laden. Der letzte Käufer geht wegen des größeren Rests beim Nichtkauf nicht an den Laden. Für ein stärkeres anderes Angebot y gilt vor der zweiten Rundung `(8 × y / (2,25 + y) + 1) / (1 + y) ≤ 2`. Es bleiben höchstens zwei Kunden für x.
- **Vier Interessenten, x kleiner als 1,25.** Ist x das stärkste eigene Angebot und sein Anteil größer als eins, bekommen Nichtkauf, Premiumanbieter und Laden je eine ganze Zuteilung. Der Premiumanbieter hat den größeren Rest. Bei einem stärkeren Angebot y und höchstens zwei Ladenkunden erhält x höchstens einen davon. Für drei Ladenkunden muss y über 2,5 liegen. Zwischen 2,25 und 2,5 hat der Nichtkauf den größeren Rest als der Laden. Vier Ladenkunden erfordern y über 6,75. In beiden Fällen liegt der Anteil von x vor der letzten Rundung unter eins.

Das Skript rundet rechnerische Grenzfälle großzügig zugunsten des Spielers. Die Schranke sagt nichts darüber aus, welcher Spielverlauf den tatsächlich höchsten Kontostand erreicht.
