# Reputation und Gespräche

**Stand:** 19. Dezember 2026  
**Stand 0.9.0.** Sechs Materialhändler reagieren mit eigenen Begrüßungen und Antworten auf das örtliche Ansehen. Die Regeln zu Dumping und Rohstoffpreisen aus E-086 bis E-088 bleiben bestehen.

## Die sechs Materialhändler

Jeder Händler hat ein Porträt und eine eigene Frage zum Sortiment. Der Spieler kann zwischen dieser Frage und **Über die Lage sprechen** wählen. Beide Gespräche gehören zum laufenden Besuch und ändern weder Preise noch Ansehen (E-091 und E-101).

| Ort | Unsere Welt | Fantasywelt |
| --- | --- | --- |
| Schmied | Hannes · „Reicht Eisen?“ | Rava · „Was summt da?“ |
| Sägewerk | Jule · „Wohin mit Restholz?“ | Elian · „Leuchtet Mondholz?“ |
| Schneider | Greta · „Wofür ist Samt?“ | Lyra · „Hält Feenseide?“ |

**Stimmung im Test.** Die Begrüßung, die Antwort auf die persönliche Frage und die Markierung am Porträt spiegeln das Verhältnis zum Spieler wider. Anfangs ist der Empfang freundlich. Nach dem ersten örtlichen Dumpingtag oder einer eigenen Materialwarnung reagieren die Händler zurückhaltend. Ab drei örtlichen Dumpingtagen wird der Ton in der ganzen Stadt abweisend. Ein Händler, der bereits für mindestens einen seiner Rohstoffe einen Aufschlag verlangt, kann schon früher abweisend reagieren.

Die Unruhe in der Stadt und das Ansehen bei den Händlern sind getrennte Hinweise. Die Stadtansicht deutet Unruhe an. Auch ein freundlich gesinnter Händler kann von Misstrauen gegenüber einer ungewöhnlichen Auslage berichten.

## Gespräche seit 0.6.0

Bei Schmied, Sägewerk und Schneider beider Welten öffnet **Über die Lage sprechen** eine zustandsabhängige Antwort. Sie beschreibt, ob die aktuellen Waren Neugier wecken, Misstrauen auslösen oder kaum auffallen. Bei begonnener Erholung und erreichten Gewöhnungspunkten kommen entsprechende Hinweise hinzu. Betroffene Lieferanten sprechen zuerst eine Warnung und später ihre höheren Rohstoffpreise an; sonst kann allgemeine Händlerverärgerung erwähnt werden. Die Aussagen nennen keine Chaos-, Gewöhnungs- oder Reputationszahlen und ändern keine Werte. Das Gespräch gehört zum laufenden Besuch und verbraucht keinen zusätzlichen Tag. Es kann mit Maus oder Tastatur geöffnet werden.

Die günstige Aufmerksamkeit bei 20 bis 40 und der langsame Chaosrückgang sind in [Chaoswert](chaoswert.md) beschrieben. Weitere Gesprächsverläufe mit Folgen für den Handel und Entscheidungen bei Tagesereignissen bleiben offen.

## Dumping erkennen

Ein Angebot gilt als Dumping, sobald mindestens eines dieser Kriterien erfüllt ist:

- Der Verkaufspreis liegt **mindestens 20 % unter dem örtlichen Produktwert**, also bei höchstens 80 % des Werts.
- Der Verkaufspreis liegt **streng unter den lokalen Vergleichskosten der Herstellung**.

Bei Preis `P`, örtlichem Produktwert `V` und lokalen Vergleichskosten `K` lautet die Prüfung `5 × P ≤ 4 × V ODER P < K`. Ganzzahlige Cent/Pfennig vermeiden eine Rundungsentscheidung an der 80-Prozent-Grenze. Genau kostendeckender Verkauf erfüllt das Kostenkriterium nicht; er kann trotzdem das Wertkriterium erfüllen. Beide Kriterien zusammen zählen als ein Dumpingangebot.

| Örtlicher Wert | Lokale Vergleichskosten | Verkaufspreis | Ergebnis |
| ---: | ---: | ---: | --- |
| 50 € | 30 € | 40 € | Dumping: genau 20 % unter Wert |
| 50 € | 30 € | 40,01 € | Kein Dumping |
| 50 € | 45 € | 42 € | Dumping: unter Vergleichskosten |
| 50 € | 45 € | 45 € | Kein Dumping |

## Lokale Vergleichskosten statt Wechselkurs

Der Nutzer hat für gemischte Zutaten **lokale Vergleichskosten** gewählt. Der Händler beurteilt, was vergleichbare Materialien in seiner eigenen Welt kosten würden. Tatsächlich bezahlte Euro- und Fantasykosten werden weiterhin getrennt geführt; diese Bewertung tauscht kein Geld und ändert keine Produktionsabbuchung.

Im Test bleibt ein lokales Material unverändert. Ein importiertes Material wird für diese Prüfung durch ein Material derselben Gruppe (Holz, Nägel, Stoff) aus der Verkaufswelt mit dem nächstliegenden Materialqualitätsbeitrag ersetzt. Bei Gleichstand entscheidet die feste Katalogreihenfolge. Der aktuelle Katalog enthält in jeder Welt passende Beiträge 10, 20 und 30.

Für Eichenholz plus magische Nägel ergeben sich bei den Anfangspreisen:

- **Unsere Welt:** Eichenholz 10 € plus vergleichbare Stahlnägel 6 € = 16 € Vergleichskosten.
- **Fantasywelt:** vergleichbares Eisenholz 14 Silber plus magische Nägel 10 Silber = 24 Silber Vergleichskosten.
- **Tatsächliche Produktion:** weiterhin 10 € und 10 Silber je Stück, vorfinanziert und getrennt abgezogen.

Für die Prüfung gelten die regulären Preise der aktuellen lokalen Woche **ohne Dumpingaufschläge**. So verändert eine normale Marktschwankung die Vergleichskosten; die Händlerreaktion erzeugt aber nicht selbst weitere Dumpingverstöße. Einkauf und tatsächliche Folgeproduktion bezahlen dagegen den jeweils veröffentlichten Preis einschließlich Aufschlag.

## Erste Händlerreaktion in 0.5.0

Bestätigt ist: Händler erhöhen zuerst die Preise der Rohstoffe, die für die Dumpingware benötigt werden. Die folgenden Zahlen und Zeitregeln konkretisieren dies als **vorläufige Testbalance**:

1. Ausgewertet werden die Angebote am Ende eines **eigenen Ladenbesuchs** in der aktiven Welt, vor dem Entfernen eventuell verkaufter Prototypen. Vorübergehend gesetzte und vor Rundenende korrigierte Preise zählen nicht. Tatsächliche Verkäufe sind keine Voraussetzung; auch ein durch Chaos blockierter Öffnungstag hat öffentlich sichtbare Preise. An anderen Ortsbesuchen gibt es keine neue Dumpingwertung.
2. Beim ersten betroffenen Angebotstag wird der Verstoß für jeden tatsächlich benötigten lokalen Rohstoff vermerkt. Ab dem zweiten entsprechenden Angebotstag steigt dessen Aufschlag um 10 Prozentpunkte; weitere Wiederholungen erhöhen ihn bis höchstens 50 %. Die Tage müssen nicht unmittelbar aufeinanderfolgen.
3. Ein Rohstoff zählt pro Tag nur einmal, auch wenn mehrere Dumpingangebote ihn verwenden. Unbeteiligte Materialien bleiben unverändert. Die Warnungen gelten je Material und Welt; Austausch des Exemplars oder des Rezepts löscht die bisherigen Warnungen desselben Rohstoffs nicht.
4. Nur Händler der betroffenen Welt reagieren auf ihre eigenen, tatsächlich verwendeten Materialien. Vergleichsmaterialien dienen nur der Kostenbewertung. Bei Eichenholz plus importierten magischen Nägeln reagieren in unserer Welt deshalb die Eichenholzpreise, nicht die Stahlnägelpreise und nicht der Schmied der anderen Welt. Vollständig importierte Ware schadet dem örtlichen Ansehen, verursacht im Test aber keinen lokalen Rohstoffaufschlag.
5. Die Erhöhung wird bei der nächsten Weltwahl dieser Welt veröffentlicht, frühestens an deren nächstem aktiven Tag. Bereits abgerechnete Kosten und Preise innerhalb eines Tages bleiben unverändert. Die inaktive Welt behält ihre zuletzt veröffentlichten Preise und ihren Ruf.
6. Der Aufschlag wird mit dem regulären Wochenpreis multipliziert und auf ganze Cent/Pfennig gerundet. Eichenholz kostet anfangs 10 €, nach dem zweiten Dumpingtag beim nächsten Besuch 11 €. Bei späterem regulärem Wochenpreis 11 € und unverändertem Aufschlag sind es 12,10 €.

Der Tagesbericht nennt Kritik der Händler und die Rohstoffe mit neu erhöhtem Aufschlag. Beim betroffenen Händler weist ein kurzer Satz auf die Reaktion hin; der sichtbare Materialpreis und die tatsächliche Abbuchung enthalten denselben Aufschlag. Es gibt keine neue frei verfügbare Anzeige des verborgenen Produktwerts.

Das interne Händleransehen wird für den Test je Welt mit 100 begonnen und an einem Öffnungstag mit mindestens einem Dumpingangebot um 1 bis mindestens 0 gesenkt. Es wird nicht als Zahl angezeigt und verändert weder Chaos noch Nachfrage zusätzlich. Die Rohstoffreaktion richtet sich nach den betroffenen Materialwarnungen. Korrekte Preise stoppen weitere Verstöße; eine automatische Erholung oder Rücknahme bestehender Aufschläge ist in diesem Schritt nicht festgelegt.

## Speicherung und Migration

Speicherformat 4 ergänzt je Welt `reputation` und `dumping_materials` (Material-ID → 1 bis 6 erfasste Angebotstage, gedeckelt). Der letzte Tagesbericht erhält `dumping` mit den erkannten Angeboten, Gründen und neu erhöhten Materialien. Numerische Prüfgründe bleiben intern.

Die Auswertung wird zusammen mit Chaos und Verkäufen vorbereitet und erst nach erfolgreicher Speicherung übernommen. Wiederholte Speicherfehler erzeugen keine zusätzlichen Aufschläge. Das Verwerfen einer Runde stellt Ruf, Warnungen und Preise des letzten gespeicherten Tages wieder her. Spielstände aus Formaten 1 bis 3 werden im Speicher migriert; vorhandenes Chaos, Gewöhnung, Ereigniszufall, Geld und Waren bleiben erhalten. Neues Händleransehen beginnt bei 100 ohne nachträgliche Dumpingbestrafung. Erst Speichern ersetzt die alte Datei und erhält deren Original als Sicherung.

## Gespräche beim Ladenbesuch

In fremden Geschäften kann sich der Spieler mit anderen unterhalten. Das Gespräch gehört zu den Tätigkeiten des Ladenbesuchs und damit zur bereits definierten Ortsbesuchsaktion (E-013).

Aus den Gesprächen kann der Spieler erkennen, dass die Leute misstrauisch werden. Er muss die Aussagen selbst deuten und mit seinen bisherigen Entscheidungen und Erfahrungen in Verbindung bringen. Die ersten Gesprächspartner sind die sechs Materialhändler.

## Der Chaoswert bleibt geheim

Jede Welt hat weiterhin einen eigenen Chaoswert. Sein Zahlenwert wird nicht angezeigt. Ereignisse am Rundenende, Hinweise in Gesprächen und die Stimmung auf der Stadtkarte lassen seine Auswirkungen erkennen.

Damit erhält der Spieler auch während eines Ladenbesuchs Hinweise auf die Stimmung. Diese sind keine Anzeige eines exakten Chaoswerts oder einer Verlustgrenze. Lernen aus Konsequenzen und eine mögliche Niederlage ohne gesonderte Vorabwarnung bleiben Teil des Spielerlebnisses.

Ein weiterer indirekter Indikator ist die Preisdifferenz einer Ware zwischen beiden Welten: Mit zunehmender Gewöhnung wird der Unterschied kleiner (E-023). Der Preisvergleich liefert einen Hinweis auf Gewöhnung; der Chaoswert bleibt verborgen. Die Regel steht in [Handel und Währungen](handel-und-waehrungen.md).

## Reputation des Spielers

Der Spieler erhält einen eigenen Reputationswert, der sein Ansehen beschreibt. Wer ständig mit Dumpingpreisen verkauft, macht sich andere Händler zu Feinden und verliert bei ihnen Ansehen. Die Preiswahl hat damit neben ihren wirtschaftlichen Folgen auch soziale Folgen.

| Größe | Bedeutung | Sichtbarkeit |
| --- | --- | --- |
| Chaoswert | Einfluss auf die jeweilige Welt; ein Wert pro Welt | Geheim, indirekt an Stadtbild, Gesprächen und Ereignissen erkennbar |
| Reputation | Ansehen des Spielers bei örtlichen Händlern; im Test getrennt je Welt | Indirekt über Bericht, Porträt, Umgangston und Rohstoffpreise. Der Zahlenwert bleibt verborgen. |

Die Reputation wird als eigene Größe geführt. Wie sie mit Chaos zusammenwirkt, ist noch offen. Aus einer Preisentscheidung folgt bisher keine festgelegte automatische Änderung beider Werte.

## Noch auszuarbeiten

F-36 in [Offene Fragen](offene-fragen.md) sammelt die verbleibenden Regeln: endgültige Balance und Gruppierung des Ansehens, Erholung, Rücknahme von Aufschlägen und spätere Eskalationsstufen. Die Dumpingdefinition und lokale Kostenbewertung sind geklärt; Rohstoffaufschläge sind die erste umgesetzte Reaktion.

Ausführliche Gespräche und weitere indirekte Hinweise gehören weiterhin zu F-14. Über die Rohstoffaufschläge hinaus sind keine Handelsverbote oder sonstigen Sanktionen festgelegt.

Grundlagen: I-057 und I-058 in der [Ideensammlung](ideensammlung.md), E-021 und E-022 in den [Entscheidungen](entscheidungen.md). Verknüpft mit [Chaoswert](chaoswert.md), [Handel und Währungen](handel-und-waehrungen.md) und [Spielablauf](spielablauf.md).
