# Chaoswert

**Stand 20. Dezember 2026 · Version 0.12.0**

Die Gewöhnung kann seit 0.12.0 auch den [Importaufschlag eines Möbels](handel-und-waehrungen.md#preisdifferenz-als-hinweis-auf-gewöhnung) verringern. Für das Weltchaos gelten weiterhin die Skala von 0 bis 100, der günstige Bereich von 20 bis 40, die langsame Erholung und zustandsabhängige Händlergespräche (E-089 bis E-091). Weltchaos 100 in einer Welt beendet die gesamte Partie (E-092). Materialpunkte, Preiswirkung, Nachfragebonus und Ereigniswahrscheinlichkeiten sind vorläufige Testwerte.

## Chaos, Gewöhnung und Spielende

**Ergänzung 0.5.0:** Dumping und erste Händlerreaktionen sind inzwischen separat umgesetzt; siehe [Reputation und Gespräche](reputation-und-gespraeche.md). Sie erhöhen Weltchaos nicht automatisch und verändern die folgenden Chaosregeln nicht.

Jede Welt führt ihren eigenen geheimen Weltchaoswert, anfangs 0, höchstens 100. Die Chaoswerte der ausgestellten Waren werden zum **Angebotschaos** addiert und ebenfalls auf 100 begrenzt. Lagerwaren zählen nicht. Jedes Ausstellungsstück zählt einmal, unabhängig von Preis, Nachfrage oder tatsächlich verkaufter Stückzahl. Die Materialkombination bestimmt den Grundwert je Zielwelt; erreichte Gewöhnung verringert ihn bis mindestens 0.

Am Ende eines aktiven Welttags zählen alle belegten Plätze im Laden und am gemieteten Wochenmarktstand dieser Welt. Liegt das Weltchaos unter dem Angebotschaos, steigt es um genau 1. Liegt es darüber, sinkt es nach drei aufeinanderfolgenden aktiven Welttagen um 1 bis mindestens zum aktuellen Angebotschaos. Gleiches oder höheres Angebotschaos setzt die unvollständige Erholungsfolge zurück. Ohne ausgestellte Waren beträgt das Angebotschaos 0, sodass vollständige Erholung möglich ist. Ein Rückgang von 60 auf 40 braucht bei durchgehend niedrigerem Angebot 60 aktive Welttage. Das Ereignisrisiko ist der höhere Wert aus Angebotschaos und aktualisiertem Weltchaos.

Bei **Angebotschaos 20 bis 40 und aktualisiertem Weltchaos höchstens 40** entsteht Neugier. Die vorläufige Nachfrage steigt für noch ungewöhnliche Angebote um 20 %. Gewöhnliche Begleitangebote erhalten keinen Bonus. Restliches Weltchaos allein erzeugt keinen Bonus; vollständig gewöhnte Waren ebenfalls nicht. Bis Risiko 40 gibt es keine schädlichen Chaosereignisse. Oberhalb von 40 wächst das Risiko schlechter Ereignisse, Untersuchungen sind erst oberhalb von 70 möglich. Erreicht der globale Chaoswert einer Welt 100, endet seit 0.7.0 die gesamte Partie nach dem gespeicherten letzten Tagesbericht. Angebotschaos 100 allein löst kein Game Over aus.

Nach je drei aufeinanderfolgenden Angebotstagen sinkt der Chaosbeitrag einer Warenart um 1. Die Senkung gilt ab dem Folgetag. Bereits erreichte Gewöhnung bleibt erhalten; nur die unvollständige Dreitagesfolge wird beim Entfernen des letzten Exemplars dieser Art unterbrochen. Dies gilt auch beim Herausnehmen und erneuten Ausstellen am selben Tag. Ein Prototypverkauf zählt noch als heutiger Angebotstag und beendet danach die Folge. Mehrere identische Ausstellungsstücke lernen gemeinsam nur einmal pro Tag.

**Konkretisierung für den Test:** Warenart bedeutet Rezept plus sortierte Material-IDs, unabhängig von Exemplar-ID, Qualität oder Verkaufspreis. Gewöhnung gehört jeweils zur Zielwelt. Ein neu gebautes identisches Exemplar übernimmt sie; eine andere Materialkombination beginnt separat. Bestückte Auslagen gelten auch an Einkaufstagen als sichtbar. Dies verursacht keine Ladenverkäufe außerhalb des eigenen Ladenbesuchs. In der inaktiven Welt pausieren Wachstum, Erholung und Gewöhnung; die Pause unterbricht keine Folge.

| Aktiver Tag / Handlung | Angebotschaos | Weltchaos danach | Ereignisrisiko |
| --- | ---: | ---: | ---: |
| Zwei Waren mit Beiträgen 8 und 6 erstmals ausstellen | 14 | 1 | 14 |
| Beide bleiben am zweiten Tag ausgestellt | 14 | 2 | 14 |
| Beide vor Abschluss des dritten Tages entfernen | 0 | 2 | 2 |
| Auslage bleibt am vierten Tag leer | 0 | 2 | 2 |
| Dritter aufeinanderfolgender Tag mit leerer Auslage | 0 | 1 | 1 |

## Vorläufige Materialwerte

Die folgenden Punkte werden pro verwendeter Materialart addiert. Es sind Testwerte, keine bestätigte endgültige Balance. Alle nicht genannten Materialien des aktuellen Katalogs haben in beiden Welten Wert 0; alle genannten haben in ihrer Herkunftswelt ebenfalls Wert 0.

| Material | Unsere Welt | Fantasywelt |
| --- | ---: | ---: |
| Stahlnägel | 0 | 8 |
| Edelstahlnägel | 0 | 24 |
| Samt | 0 | 12 |
| Eisenholz | 4 | 0 |
| Mondholz | 12 | 0 |
| Magische Nägel | 8 | 0 |
| Runennägel | 12 | 0 |
| Spinnenseide | 6 | 0 |
| Feenseide | 12 | 0 |
| Ebenholz | 0 | 20 |
| Titanbeschläge | 0 | 16 |
| Kaschmir | 0 | 14 |
| Bernstein | 0 | 18 |
| Drachenholz | 20 | 0 |
| Mithrilbeschläge | 16 | 0 |
| Phönixseide | 14 | 0 |
| Sternenkristall | 18 | 0 |

### Einzelstücke in der Ladenauslage

Ein Küchenstuhl aus Ebenholz und Titanbeschlägen bringt in der Fantasywelt anfangs **36 Punkte** mit. Bei einer ansonsten leeren Auslage und niedrigem Weltchaos weckt er Neugier. Zu 120 S und 1 Pfennig liegt er über jedem örtlichen Stuhlbudget. Die Nachfrage bleibt trotz Neugier bei null. Der Stuhl bleibt stehen und zählt für die Gewöhnung. Bei einem Verkauf am Folgetag zählt er noch einmal zum Angebotschaos. Danach endet die angefangene Gewöhnungsfolge, wenn kein gleiches Exemplar mehr ausgestellt ist.

Bleibt derselbe Stuhl auf Tischlerstufe 1 durchgehend im Angebot, sinkt sein Wert in der Fantasywelt von 104 S auf 100,50 S nach 108 Angebotstagen. Von den 35 S für importierte Materialien entfallen dann 3,50 S. Der Bonus von 12 S für das Einzelstück bleibt vollständig erhalten. In unserer Welt ist er weiterhin 88 € wert.

Die goldgerahmte Plakette „Einzelstück“ kennzeichnet die [besondere Verkaufsregel](herstellungs-kosten-verkaufsregeln.md). Auch ein vollständig heimisches Einzelstück trägt sie und hat einen Chaosbeitrag von 0.

### Laden und Wochenmarktstand am selben Tag

Am Markttag wird die Summe aus den drei Ladenplätzen und den drei Standplätzen der aktiven Welt gemeinsam auf 100 begrenzt. Jedes ausgestellte Möbel zählt auch dann, wenn der Standkunde es ablehnt und es nach Marktschluss ins Lager zurückkehrt. Unverbaute Rohstoffe im Lager bleiben ohne Einfluss. In der anderen Welt pausiert die Berechnung.

Steht der oben beschriebene Stuhl im Fantasygeschäft und stehen zwei weitere gleichartige Stühle erstmals auf dem Markt dieser Welt, ergeben sich vor Gewöhnung **36 + 36 + 36 = 108 Punkte**. Das Angebotschaos beträgt 100. Das Weltchaos steigt bei einem Startwert von 0 an diesem Tag auf 1. Die Marktabrechnung betrifft nur die Standstücke. Im Laden findet an diesem Tag kein Verkauf statt.

Damit bleibt das bekannte Küchenstuhlbeispiel aus Eichenholz und magischen Nägeln in der Fantasywelt unverändert. Derselbe Stuhl hat in unserer Welt anfangs Chaosbeitrag 8. Ein Polsterstuhl aus Mondholz, Runennägeln und Feenseide erreicht dort 36. In der Fantasywelt erreicht ein Polsterstuhl aus Eichenholz, Edelstahlnägeln und Samt ebenfalls 36. Ein solches Exemplar erreicht den günstigen Bereich, zwei erreichen 72, drei überschreiten rechnerisch 100 und werden auf 100 begrenzt. Weltchaos wächst auch bei sofort sehr hoher Auslage nur um 1 pro aktivem Tag; Gewöhnung wirkt dem langfristig entgegen.

## Ereignisse und Abrechnung im Test

Bis Risiko 40 ist das Ereignis Neugier bei passendem Angebotschaos, sonst Ruhe. Oberhalb von 40 wird ein gleichverteilter Wurf von 0 bis 99 mit drei kumulativen Schwellen verglichen, wobei `R` das Ereignisrisiko ist. Die erste passende Zeile bestimmt das Ereignis; andernfalls bleibt der Abend ruhig.

| Prüfung in dieser Reihenfolge | Ereignis | Verbleibende Nachfrage |
| --- | --- | ---: |
| Wurf kleiner als `min(40, max(0, R − 70) × 2)` | Unangenehme Aufmerksamkeit: Untersuchung | 0 % |
| Wurf kleiner als `min(75, max(0, R − 50) × 2)` | Misstrauen macht die Runde | 50 % |
| Wurf kleiner als `min(95, (R − 40) × 4)` | Gerüchte in der Nachbarschaft | 80 % |
| Sonst | Ein ruhiger Abend | 100 % |

Bei Risiko 41 gibt es 4 % Gerüchte und 96 % Ruhe. Bei 60 sind es 20 % Misstrauen, 60 % Gerüchte und 20 % Ruhe. Bei 100 sind es 40 % Untersuchung, 35 % Misstrauen, 20 % Gerüchte und 5 % Ruhe. Das sind vorläufige Testwahrscheinlichkeiten.

**Testbalance seit 0.7.1.** Beim Besuch des eigenen Ladens erhöht Neugier die berechnete Nachfrage für jedes noch ungewöhnliche Angebot um 20 %. Das Ergebnis wird pro Angebot kaufmännisch auf ganze Interessenten gerundet. Bei 3 Interessenten steigt die Nachfrage auf 4 (3 × 1,2 = 3,6), bei 2 bleibt sie bei 2 (2 × 1,2 = 2,4). Bei negativen Ereignissen wird weiterhin abgerundet. Bei Misstrauen bleibt von 3 Interessenten beispielsweise 1 übrig (3 × 0,5 = 1,5).

Nach dem Chaosereignis kann das Stadtgeschehen die Nachfrage nach einem Angebot verändern. Erst dann greifen Tageslimit und Finanzierung. Bei Nachfrage 0 bleibt auch ein unfinanzierbarer Prototyp in der Auslage. Bei anderen Ortsbesuchen gibt es keine Ladenverkäufe.

Für die Abrechnung zählt die Gewöhnung vom Tagesanfang. Das gilt für den Neugierbonus, den heutigen Produktwert im Laden, die Dumpingprüfung und die Zahlungsbereitschaft am Wochenmarktstand. Eine am Abend erreichte Senkung gilt ab dem nächsten aktiven Tag dieser Welt. Bis zum erfolgreichen Speichern bleibt der Tageszustand unverändert. Wiederholte Speicherfehler vervielfachen keine Wirkung. Der Zufallsstartwert der Partie hält zusammen mit Welt und Welttag den Ereigniswurf auch beim erneuten Laden stabil.

Die Spieleroberfläche zeigt Ereignis und Handelsfolgen, keine Chaoszahlen, Chancen oder Gewöhnungszähler. Bei Schmied, Sägewerk und Schneider öffnet „Über die Lage sprechen“ Hinweise auf die aktuelle Aufmerksamkeit, Misstrauen, beginnende Erholung, erreichte Gewöhnung und Händlerverärgerung. Gespräche kosten keinen zusätzlichen Tag und ändern keine Werte.

Version 0.7.1 behält Speicherformat 5 bei. Dieses ergänzt je Welt `recovery_days` und versionierte Ereignisdiagnosen. Formate 1 bis 4 werden migriert. Vorhandenes Weltchaos wird bis zur Obergrenze beibehalten; die erreichte Gewöhnung wird proportional von den alten auf die neuen Materialpunkte übertragen und abgerundet, vollständig gewöhnte Waren bleiben gewöhnt. Angefangene Gewöhnungsfolgen bleiben erhalten, Erholung beginnt bei 0. Historische Tagesberichte und Ereignisse bleiben nach den damaligen Regeln gültig. Geld, Waren, Ansehen und Zufallsstartwert bleiben erhalten; vor Format 3 entsteht ein stabiler Zufallsstartwert. Erst erfolgreiches Speichern ersetzt die bisherige Datei und sichert deren Original.

**Omas Erbe in 0.8.0.** Die Forderung an Welttag 1 ergänzt das normale Ereignis und lässt dessen Nachfragewirkung unverändert. Beim Betreten von Tag 366 gibt es keine weitere Handelsrunde und damit keinen neuen Chaoswurf. Erreicht Weltchaos zuvor 100, endet die gesamte Partie auch nach einer erfolgreichen Zahlung in der anderen Welt. Format 6 übernimmt frühere Partien als freies Spiel mit den bisherigen Chaosregeln.

Seit Format 8 können Spielstände Gewöhnung an exotische Materialkombinationen enthalten. Version 0.12.0 berechnet die Preiswirkung auch für frühere Spielstände aus der gespeicherten Gewöhnung. Alte Tagesberichte und abgeschlossene Verkäufe bleiben erhalten. Die [Erholung des Händleransehens](reputation-und-gespraeche.md) hat einen eigenen Zähler je Welt.

## Bestätigter Kern

Jede Welt hat einen eigenen Chaoswert. Seit E-089 ist ein mäßig auffälliges Angebot erwünscht: 20 bis 40 bringt Neugier, während hohe Unruhe schadet. Das ersetzt die ursprüngliche Vorgabe, beide Werte stets möglichst niedrig zu halten, und präzisiert den Handel ohne übermäßigen Einfluss auf die Welten.

Der gemeinte Einfluss umfasst eine Mischung aus:

- wirtschaftlichen Veränderungen,
- der Einführung fremder Technik oder Magie,
- dem möglichen Bekanntwerden der anderen Welt.

## Chaoswerte pro Welt

| Welt | Zugeordneter Wert | Ziel |
| --- | --- | --- |
| Unsere Welt | Eigener Chaoswert für unsere Welt | Mäßige Aufmerksamkeit nutzen, hohe Unruhe vermeiden |
| Fantasywelt | Eigener Chaoswert für die Fantasywelt | Mäßige Aufmerksamkeit nutzen, hohe Unruhe vermeiden |

Die getrennte Führung ist bestätigt (E-012; F-15 geklärt). In 0.4.0 beginnen beide Werte bei 0. Ereignisse wirken im Test nur auf die aktive Welt; eine künftige Wirkung über Weltgrenzen bleibt offen.

## Risikowaren erhöhen Chaos

**Bestätigte Antwort auf F-16 vom 8. Oktober 2026, E-024:** Das Anbieten von Risikowaren erhöht den Chaoswert der betroffenen Welt. Das Risiko bezieht sich auf die jeweilige Zielwelt.

| Ursache | Beschriebene Wirkung |
| --- | --- |
| Zu merkwürdige Gegenstände oder Waren | Auffällige Eigenschaften passen nicht zur Welt und können Verdacht auslösen. |
| Entwertung anderer Waren | Durch das Angebot werden andere Waren wertlos; die wirtschaftliche Veränderung erhöht Chaos. |

Bereits das Angebot löst die oben beschriebene Berechnung aus. E-083 bis E-085 konkretisieren Tageswachstum und Gewöhnung. Seit 0.6.0 sinkt das Weltchaos bei anhaltend niedrigerem Angebotschaos. Gezielte Beruhigung durch Ereignisse bleibt eine spätere Möglichkeit.

## Bestätigte Problembeispiele

| Angebot | Betroffene Welt | Beschriebene Wirkung |
| --- | --- | --- |
| Ein zu früh angebotenes Mobiltelefon | Fantasywelt | Irritiert die Welt |
| Magische Heiltränke | Unsere Welt | Bringen die Welt durcheinander |
| Ogerfleisch | Unsere Welt | Schmeckt anders und sieht anders aus. Wird der Verdacht untersucht, ist eine DNA-Analyse problematisch. |
| Eine Uhr | Fantasywelt | Als weiteres Beispiel für eine Risikoware genannt; Uhrentyp und konkrete Veränderung noch offen. |

Die Beispiele beschreiben qualitative Wirkungen und zeigen problematische Warenarten. Feste Chaosmengen, Verbote und konkrete Sanktionen sind damit noch nicht festgelegt.

Die Beispiele Ogerfleisch und Uhr stammen aus E-025. Beim Ogerfleisch ist eine Folge aus Auffälligkeit, Verdacht und möglicher Untersuchung beschrieben. Ein konkreter DNA-Befund und dessen weitere Folgen sind noch nicht festgelegt.

## Zeitpunkt eines Angebots

Der Zeitpunkt eines Angebots beeinflusst, wie lange eine Ware bereits bekannt ist. Nach je drei aufeinanderfolgenden Angebotstagen sinkt ihr Risikobeitrag in der aktiven Welt. Bei einem auffälligen Import kann gleichzeitig der Aufschlag sinken. Ein tatsächlicher Verkauf ist für beide Wirkungen entbehrlich.

**Beispiel für 0.12.0.** Ein Küchenstuhl aus Kiefer und Stahlnägeln auf Tischlerstufe 1 ist in der Fantasywelt anfangs 37,50 S wert. Seine Zutaten erhalten dort zusammen 15 S Importaufschlag. Der anfängliche Risikobeitrag von 8 sinkt nach den ersten drei Angebotstagen um 1. Am vierten Tag fällt der Wert um ein Achtel der maximalen Senkung von 1,50 S, gerundet um 19 Pfennig. Er beträgt dann 37,31 S. Nach 24 durchgehenden Angebotstagen sind es 36 S. In unserer Welt behält der Stuhl durchgehend seinen Wert von 30 €.

Der Preisabstand gibt damit einen indirekten Hinweis auf Gewöhnung (E-023). Bei einer unauffälligen Kombination oder einem bereits niedrigeren örtlichen Wert entfällt die Senkung. Dasselbe gilt, wenn der Wert eines Einzelstücks schon ohne Importaufschläge das höchste Käuferbudget erreicht. Auch dann können andere Waren und das bisherige Weltchaos zu Unruhe führen. Die genauen Grenzen und beide Handelsrichtungen erläutert [Handel und Währungen](handel-und-waehrungen.md#preisdifferenz-als-hinweis-auf-gewöhnung).

## Auswirkungen entdecken

**Bestätigte Antworten vom 8. Oktober 2026, E-020 und E-021:** Die Chaoswerte bleiben geheim und sind nur indirekt ersichtlich. Der Spieler bekommt Auswirkungen anhand der Ereignisse am Rundenende zu sehen und kann beim Besuch fremder Geschäfte Gespräche führen. Daraus kann er erkennen, dass die Leute misstrauisch werden.

Die Chaoswerte werden intern geführt; ihr Zahlenwert wird nicht angezeigt. Gesprächshinweise können bereits während eines Ladenbesuchs wahrnehmbar sein. Der Spieler muss Aussagen, Ereignisse und eigenes Handeln selbst in Zusammenhang bringen. Eine exakte Risikoprognose oder Verlustgrenze wird dadurch nicht angezeigt.

Eine Entscheidung kann das Spiel kosten, ohne dass vorher eine gesonderte Warnung erscheint. Die Erkenntnis, durch unzureichendes Nachdenken verloren zu haben, gehört ausdrücklich zum gewünschten Spielerlebnis. Zu hohes Chaos beendet die Partie vorzeitig mit Game Over (E-031). Der Grenzwert ist seit E-092 Weltchaos 100 in mindestens einer Welt.

Der PDF Vorschlag, gefährliche Verkäufe zwingend vorab erkennbar zu machen und eine unvermittelte Niederlage zu vermeiden (I-043), bleibt verworfen. Indirekte Hinweise in Gesprächen sind ausdrücklich möglich; eine gesonderte Vorabwarnung ist nicht erforderlich. Nach jeder beendeten Tagesrunde folgt ein Ereignis mit Reaktion und gegebenenfalls Entscheidung; danach wird der Tagesabschluss präsentiert (E-032). Gesprächsinhalte, konkrete Ereignisse, Folgen und Reaktionsmöglichkeiten werden weiterhin bei F-14, F-27 und F-29 ausgearbeitet.

## Reputation als eigene Größe

Der Spieler benötigt außerdem einen Reputationswert für sein Ansehen. Wiederholte Dumpingpreise verschlechtern das Verhältnis zu anderen Händlern (E-022). Die Entwertung anderer Waren durch das eigene Warenangebot ist dagegen als Chaosursache bestätigt (E-024). Reputation und Chaos beschreiben unterschiedliche Größen: das Ansehen des Spielers und den Einfluss auf die jeweilige Welt. Ihre Wechselwirkung ist noch offen. Die Regeln und das bestätigte Preisbeispiel stehen in [Reputation und Gespräche](reputation-und-gespraeche.md).

## Akzeptanz und weitere Risiken aus dem PDF

**Zusätzliche Vorschläge aus dem PDF, Seiten 2, 4 und 5:** Produktakzeptanz und Kundenerwartung ergänzen den Chaoswert. Sie beschreiben unterschiedliche Aspekte einer Ware und ihres Angebots.

| Größe | Bezug | Bedeutung im PDF Vorschlag |
| --- | --- | --- |
| Chaos | Welt | Wie stark die Welt destabilisiert ist |
| Akzeptanz oder Gewöhnung | Ware in der Zielwelt | Wie vertraut und selbstverständlich ein fremdes Produkt geworden ist |
| Kundenerwartung | Laden und Sortiment | Welche Waren Kunden dort suchen; beeinflusst die Absatzchancen |
| Handelswert | Ware und Markt | Wirtschaftlicher Nutzen; konkrete Preise und Gewinnspannen offen |

**Beispiel aus dem PDF:** Brot in einer Apotheke ist in unserer Welt unauffällig, wird dort aber weniger gezielt gesucht. Ein magischer Heiltrank passt zum erwarteten Angebot und kann trotzdem starkes Chaos verursachen. Gute Ladenpassung bedeutet daher keine hohe Akzeptanz und keine geringe Chaoswirkung.

Eine fremde Ware kann durch Gewöhnung später weniger riskant handelbar werden. Das PDF nennt kleine, vorsichtige Feuerzeugverkäufe in der Fantasywelt als Beispiel. Wiederholte Verkäufe und aktive Zeit können Akzeptanz steigern; an ruhigen aktiven Tagen kann Chaos sinken. Die inaktive Welt pausiert nach diesem Vorschlag auch diese Entwicklungen. Steigende Akzeptanz beseitigt bereits entstandenes Chaos nicht automatisch. I-032 und I-033; Berechnung und Grenzen bleiben bei F-16 und F-31 offen.

**Bestätigtes Chaosende:** Zu hohes Chaos soll zu vorzeitigem Game Over führen (E-031, I-068). Seit E-089 ist 100 die feste Obergrenze der Skala. Seit 0.7.0 führt Weltchaos 100 in einer Welt nach dem gespeicherten Tagesbericht zum Game Over. Laden öffnet direkt das Ende; weitere Spielaktionen sind gesperrt. Die vier Endtypen stehen in [Spielenden](spielenden.md).

**Verworfener Informationsvorschlag:** Die verpflichtende Voraberkennung gefährlicher Verkäufe und Warnung vor einer sicheren Niederlage aus dem PDF (I-043) gilt nach E-020 nicht. Folgen werden über Ereignisse und Gesprächshinweise erfahrbar (E-021). Ein zusätzlicher Aufmerksamkeitswert bleibt eine optionale interne Erweiterung (I-044); er ist bisher weder mit Reputation gleichgesetzt noch als Anzeige festgelegt.

## Regeln, die noch festgelegt werden müssen

**Bestätigter Ablauf, E-032:** Nach dem Beenden der Runde folgt ein Ereignis mit möglicher Reaktion oder Entscheidung; zuletzt wird der Tagesabschluss präsentiert. Für 0.4.0 gelten die Berechnungsreihenfolge und angebotsabhängige Chaosregel oben. Die Einbindung späterer Ereignisentscheidungen bleibt offen. Siehe I-023 bis I-025, I-060 und I-071 in [Ideensammlung](ideensammlung.md) sowie den Ablauf in [Spielablauf](spielablauf.md).

| Thema | Offene Entscheidung | Frage-ID |
| --- | --- | --- |
| Entstehung und Rückgang | Tageswachstum und Gewöhnung umgesetzt; Materialbalance und gezielt beruhigende Ereignisse weiter ausarbeiten. | F-16, E-024, E-083 bis E-085 |
| Wechselwirkungen | Können die Folgen eines Ereignisses beide Chaoswerte beeinflussen? | F-05 und F-06 |
| Zeitpunkt | Preisdifferenz als Indikator geklärt: Mehr Gewöhnung verringert den Unterschied. Was bedeutet „zu früh“, und welche Bedingungen gelten für einen geeigneten Zeitpunkt? | F-17, E-023 |
| Produktakzeptanz | Dreitagesregel und Chaoswirkung umgesetzt; Preisangleichung noch auszuarbeiten. | F-31 |
| Information und Reaktion | Ereignisse und Gespräche liefern indirekte Hinweise. Wie werden sie konkret dargestellt, und welche Reaktionen sind vor einer Niederlage möglich? | F-14 |
| Risikoinformation | Geklärt: geheime Chaoswerte; indirekte Hinweise durch Auswirkungen, Gespräche und die Preisdifferenz als Gewöhnungsindikator. | F-35, E-020, E-021 und E-023 |
| Reputation | Wie wird das Ansehen geführt und verändert, und wie wirkt es mit Chaos zusammen? | F-36 |
| Grenze und Konsequenzen | Weltchaos 100 führt seit 0.7.0 zum Game Over der gesamten Partie. Das Chaosende hat Vorrang vor den Schuldenenden. | F-07, F-12, E-031 und E-097 |

Die Chaosformel ist bestätigt; Materialpunkte und Ereignisschwellen sind vorläufige Testbalance. Die Verlustgrenze ist seit E-092 Weltchaos 100 in mindestens einer Welt.

## Vorschlag zur Prüfung einer Ware

Für eine Beispielware diese Punkte beschreiben:

1. Welchen Nutzen hat sie für Käufer in der Zielwelt?
2. Welche wirtschaftlichen, technischen, magischen oder wissensbezogenen Folgen könnte sie auslösen?
3. Was unterscheidet einen einzelnen Verkauf von einer größeren Verbreitung?
4. Welche Rolle spielt der Zeitpunkt des Angebots?
5. Welche Ereignisse oder Gesprächshinweise zeigen die Auswirkungen, und welche Zusammenhänge kann der Spieler daraus selbst erschließen?

Aus dem Beispiel anschließend eine Spielregel ableiten. Zunächst genügt eine Beschreibung der Wirkung; eine Zahlenformel folgt erst nach der Klärung des gewünschten Verhaltens.

Verknüpfte Dokumente: [Spielablauf](spielablauf.md), [Welten und Shop](welten-und-shop.md), [Offene Fragen](offene-fragen.md), [Entscheidungen](entscheidungen.md), [PDF Abgleich](pdf-abgleich.md).
