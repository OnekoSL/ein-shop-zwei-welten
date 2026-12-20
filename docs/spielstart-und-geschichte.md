# Spielstart und Geschichte

**Stand:** 19. Dezember 2026  
**Stand der Umsetzung in 0.9.0.** Neue Partien beginnen mit Omas Erbe. Die drei Schwierigkeitsstufen, die beiden Gläubigerbesuche je Welt und die [Spielenden](spielenden.md) aus 0.8.0 bleiben bestehen. Omas Brief und das Geschäftsbuch helfen beim Wiedereinstieg (E-104).

## Reihenfolge des Spielbeginns

1. **Schwierigkeit wählen.** Vor Spielbeginn sind die beiden Forderungen für Leicht, Normal und Schwer sichtbar. Normal ist vorausgewählt. Die Auswahl gilt für die gesamte Partie.
2. **Die Tischlerei übernehmen.** Zum Erbe gehören beide Läden und ein gemeinsames magisches Lager. Darin liegen zwei Küchenstühle sowie Holz und Nägel für zwei weitere. Beide Kassen und Auslagen sind leer.
3. **Omas Brief lesen.** Sie warnt vor Chaos und nennt ihre letzten Verkaufspreise. Den Küchenstuhl aus Kiefer hat sie für 20 € verkauft, den aus Fichte für 15 Silbergroschen. Der Brief verbraucht keinen Tag. Über **Omas Brief** kann der Spieler ihn später jederzeit erneut lesen.
4. **Die erste Welt frei wählen.** Beide Welten beginnen an Tag 1 mit leeren Auslagen. Auf der Stadtkarte kann der Spieler den eigenen Laden wählen und einen geerbten Stuhl anbieten oder einen anderen Ort besuchen. Sobald ein Angebot ausliegt, führt auch **Direkt zum Laden** aus der Weltwahl dorthin (E-102).
5. **Die Forderungen erhalten.** Am Ende des ersten Tages jeder Welt erscheinen dort die Gläubiger. Je nach erster Weltwahl melden sich zuerst die Kredithaie unserer Welt oder die Halsabschneider der Fantasywelt.

Der [Startbestand](testsortiment-und-startbestand.md) ist für alle drei Stufen gleich. Der Spieler legt die Preise selbst fest. Bei leerer Kasse und vorhandener Nachfrage verkauft er zunächst das ausgestellte Exemplar. Mit dem Erlös kann er weitere Verkäufe vorfinanzieren.

## Schulden in beiden Welten

**Testwerte seit 0.8.0.** Nur die beiden Forderungen ändern sich mit der Schwierigkeit. Die Beträge werden im Spielstand festgehalten. Eine Goldmark (GM) entspricht 100 Silbergroschen.

| Schwierigkeit | Unsere Welt · Kredithaie | Fantasywelt · Halsabschneider |
| --- | ---: | ---: |
| Leicht | 20.000 € | 120 GM |
| Normal | 80.000 € | 600 GM |
| Schwer | 180.000 € | 2.600 GM |

**Ziel der Abstimmung (E-095).** Auf Leicht und Normal sollen beide Schulden mit heimischen Rohstoffen bezahlbar sein. Auf Schwer soll das gute Ende den Handel zwischen beiden Welten erfordern. Maßgeblich sind allein die beiden verfügbaren Geldbeträge. Der Spieler muss keine bestimmte Ware importiert haben. Wer nur die Euroforderung bezahlt, kann auch auf Schwer einen Teilerfolg erreichen.

Die Beträge berücksichtigen die unterschiedlichen Verdienstmöglichkeiten beider Welten. Es gibt keinen Wechselkurs und keinen direkten Währungstausch (E-053).

### Warum auf Schwer Handel zwischen den Welten nötig ist

Für die Fantasywelt ergibt sich mit ausschließlich örtlichen Rohstoffen in 0.12.0 eine [rechnerische Obergrenze von **2.583,349 GM**](gewinnobergrenze.md). Selbst diese für den Spieler günstige Rechnung bleibt unter der Forderung von **2.600 GM**.

Die Rechnung erlaubt 365 Verkaufstage ohne Zeitaufwand für Einkauf und Lernen. Sie setzt durchgehend die günstigsten Materialpreise von 90 % des Basispreises an. Die Auswertung von 540 Kombinationen aus Rezept, einheimischen Materialien und Tischlerstufe berücksichtigt alle Stückpreise bis zum höchsten Kundenbudget. Mehrere Angebote einer Kategorie teilen sich die Nachfrage. Für drei Auslagenplätze zusammen ergibt das nach Materialkosten höchstens 274,50 + 217,10 + 200,50 = 692,10 Silbergroschen pro Tag.

Omas Fichtenstuhl und die Rohstoffe für einen zweiten sind bereits bezahlt. Die Rechnung berücksichtigt dafür einmalig 14,40 Silbergroschen eingesparte Materialkosten. Hinzu kommen in der Rechnung 504 Silbergroschen für alle persönlichen Holzwünsche und höchstens 5.200 Silbergroschen für 26 günstige Stadtereignisse. Insgesamt ergeben sich 365 × 692,10 + 14,40 + 504 + 5.200 = 258.334,90 Silbergroschen. Es fehlen mindestens 16,651 GM. Deshalb müssen im Fantasyladen auch Waren mit Material aus unserer Welt Käufer finden.

Für die [Aushilfe mit Eisenholz](konkurrenz.md) muss man mindestens einen dieser Verkaufstage im Sägewerk verbringen. Der mögliche zusätzliche Erlös aller 13 Lieferungen zusammen ist kleiner als der angesetzte Tagesgewinn. Die Obergrenze bleibt deshalb gültig.

Davon getrennt spielt die [automatische Prüfung der Spielbalance](../tools/qa_balance.gd) die drei Stufen vom Erbe bis zur zweiten Zahlung durch. Auf Leicht und Normal nutzt sie heimische Rohstoffe, auf Schwer kombiniert sie Material aus beiden Welten.

### Fester Ablauf der Rückzahlung

| Lokaler Welttag | Ereignis |
| --- | --- |
| Tag 1 | Nach dem Tagesgeschäft stellen die Gläubiger zusätzlich zum normalen Tagesereignis ihre Forderung. |
| Tag 365 | Letzter regulärer Ortsbesuch in dieser Welt. Der Erlös dieses Tages kann noch zur Zahlung beitragen. |
| Tag 366 | Bei der Wahl dieser Welt ziehen die Gläubiger die Forderung vor jeder weiteren Handlung ein. Es gibt keinen Ortsbesuch und keinen Verkaufstag mehr. |

Jede Welt zählt nur ihre eigenen aktiven Tage. Die Frist der anderen Welt pausiert. In der Weltwahl sieht der Spieler vor der Fälligkeit, welcher Betrag noch fehlt oder ob die Summe bereitliegt. Das Geld bleibt bis zur Abrechnung frei verfügbar. Für die Zahlung zählt der verfügbare Kassenbestand in der jeweiligen Währung. Das [Geschäftsbuch](spielablauf.md#geschäftsbuch) weist Gläubigerzahlungen getrennt vom Geschäftsgewinn aus.

**Vorzeitige Tilgung ist nicht möglich.** Der Spieler muss das Geld bis zum zweiten Besuch erwirtschaften und bereithalten. Dann nehmen die Gläubiger die geschuldete Summe. Kann er nicht bezahlen, nehmen sie den Laden in der betreffenden Welt auseinander.

Nach der Abrechnung sind in dieser Welt keine weiteren Tageszüge möglich. Das gemeinsame Lager und die verbleibenden Geldbestände sind für die andere Welt weiter verfügbar. Die [Spielenden](spielenden.md) beschreiben die Folgen für die Auslage und die Entscheidung nach der ersten Zahlung.

## Vier Spielenden

Erreicht Weltchaos in einer Welt 100, endet die gesamte Partie vorzeitig. Zwei gescheiterte Zahlungen führen ebenfalls zur Niederlage. Eine bezahlte Schuld ermöglicht einen Teilerfolg mit Verbleib in dieser Welt. Ist bereits die erste Abrechnung erfolgreich, kann der Spieler die noch offene Seite sofort oder später ausdrücklich aufgeben. Beide bezahlten Schulden ergeben das gute Ende (E-031 und E-097).

Eine neue Aufgabe nach dem guten Ende ist als mögliche Fortsetzung vorgesehen (I-069). Die Endbedingungen und die Unterscheidung zwischen noch offenen und gescheiterten Zahlungen stehen in [Spielenden](spielenden.md).

## Bestehende Spielstände und Betriebskosten

Version 0.9.0 übernimmt Spielstände der Formate 1 bis 6 in Format 7 (E-098 und E-105). Die Formate 1 bis 5 laufen als freies Spiel ohne nachträgliche Schulden oder zusätzliche Startwaren weiter. Ein bereits erreichtes Chaosende bleibt erhalten. Bei Format 6 wird der bisherige Spielmodus übernommen. Eine Partie mit Omas Erbe behält ihre Schwierigkeitsstufe und die bisherigen Abrechnungen.

Das Geschäftsbuch beginnt mit dem ersten nach dem Update abgeschlossenen Tag. Vorhandenes Geld und frühere Tagesberichte erzeugen keine nachträglichen Umsätze. Der Brief gehört nur zu Partien mit Omas Erbe.

Der aktuelle Entwurf sieht keine laufenden Betriebskosten vor (F-30, I-067). Schuldenfrist, Risikowaren und Reputation erzeugen bereits Entscheidungsdruck. Regelmäßige Betriebskosten würden vor allem zusätzliche Verwaltung erzeugen. Wareneinkäufe und die vorgesehene Miete eines eigenen Marktstands bleiben Ausgaben der gewählten Aktionen.

## Noch auszuarbeiten

Die Auswahl weiterer Berufe und Geschäfte beim Start (F-22) und die endgültige Balance der Forderungen (F-30) bleiben offen.

Grundlagen: I-062 bis I-069 und I-030 in der [Ideensammlung](ideensammlung.md), E-026 bis E-031, E-094 bis E-098 und E-102 bis E-105 in den [Entscheidungen](entscheidungen.md). Verknüpft mit [Spielidee](spielidee.md), [Spielablauf](spielablauf.md), [Spielenden](spielenden.md), [Handel und Währungen](handel-und-waehrungen.md) und [Offene Fragen](offene-fragen.md).
