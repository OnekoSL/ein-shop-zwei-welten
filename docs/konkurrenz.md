# Konkurrenz und Aushilfe

**Stand 0.12.0 vom 20. Dezember 2026.** Im eigenen Laden und auf dem Wochenmarkt zeigt der Reiter **Konkurrenz** die örtlichen Tischlereien, ihre aktuellen Preise und ihr Verhältnis zum Spieler. Rabatthöhen, Termine und Auswirkungen sind Testwerte.

| Welt | Alltagsmöbel | Feine Möbel |
| --- | --- | --- |
| Unsere Welt | Frank liefert unter anderem Schulbänke. | Isabel arbeitet an einer Hochzeitstafel. |
| Fantasywelt | Brina baut Bänke für die Bergwacht. | Silvan fertigt Lesepulte für die Sternwarte. |

## Rabatttage

An Welttag 8 und danach alle 28 örtlichen Tage prüft das Spiel die Verkäufe der vergangenen sieben Tage. An den Prüfterminen wechseln sich Alltagsmöbel und Feine Möbel ab. Die inaktive Welt pausiert.

Hat sich ein Rezept mindestens fünfmal verkauft, senkt der zuständige Betrieb für diesen einen Tag den Preis in der Kategorie des meistverkauften Rezepts. Das Geschäftsbuch liefert die verkauften Stückzahlen aus dem Laden und vom Marktstand. Materialvarianten desselben Rezepts zählen zusammen. Bei Gleichstand entscheidet die Reihenfolge im Rezeptkatalog. Ältere Buchungen ohne Stückzahlen bleiben unberücksichtigt.

Beispielsweise lösen sechs verkaufte Polsterstühle eine Aktion für Stühle aus. Der Konkurrent bietet seinen Küchenstuhl günstiger an. Beide Stuhlrezepte konkurrieren um dieselbe [Nachfrage](nachfrage-und-konkurrenz.md). Die übrigen Preise und die Qualität bleiben unverändert.

## Gespräche auf dem Wochenmarkt

Ein Gespräch ist pro Person und Markttag möglich, auch ohne eigenen Stand. Es verbessert das Verhältnis um eine Stufe. Die nächste Rabattaktion dieses Betriebs fällt bei freundlichem Verhältnis kleiner aus.

| Verhältnis | Verärgert | Kühl | Neutral | Freundlich | Herzlich |
| --- | ---: | ---: | ---: | ---: | ---: |
| Rabatt | 5 % | 4 % | 3 % | 2 % | 1 % |

Jede Person beginnt neutral. Das Verhältnis ist unabhängig vom [Ansehen bei Materialhändlern](reputation-und-gespraeche.md).

## Hilfe bei Lieferengpässen

Einmal in jedem Abschnitt von 28 Welttagen bittet eine der beiden Personen um fünf Posten Eichenholz oder in der Fantasywelt um fünf Posten Eisenholz. Der Zufallsstartwert der Partie legt Datum und Person je Welt fest. Erneutes Laden ändert die Bitte nicht. Die Antwort ist an diesem Tag im Laden oder auf dem Wochenmarkt möglich.

| Antwort | Geld und Lager | Verhältnis |
| --- | --- | --- |
| Zum Einkaufspreis | Fünf Posten zum regulären Wochenpreis abgeben | Zwei Stufen besser |
| Mit Aufpreis | Fünf Posten mit 10 % Aufschlag abgeben, Zuschlag höchstens 8 € oder 8 Silbergroschen | Eine Stufe schlechter |
| Ablehnen | Keine Änderung | Zwei Stufen schlechter |
| Unbeantwortet lassen | Keine Änderung | Unverändert |

Maßgeblich ist der reguläre örtliche Einkaufspreis dieser Woche. Frühere Einkaufskosten und persönliche Rohstoffaufschläge spielen dabei keine Rolle. Die Lieferung verbraucht fünf unverbaute Posten aus dem gemeinsamen Lager. Die Zahlung fließt einmalig in die örtliche Kasse.

## Prüfung

[qa_rivals.gd](../tools/qa_rivals.gd) prüft unter anderem die Nachfrage am Rabatttag, Gespräche, alle Antworten, die getrennten Kalender und die Übernahme älterer Spielstände. Der Test benötigt ein importiertes Godot-Projekt und ein separates Ausgabeverzeichnis.

```powershell
$godot = (Resolve-Path .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe).Path
$test = (Resolve-Path .\tools\qa_rivals.gd).Path
& $godot --headless --path game --script $test -- (Join-Path (Get-Location) 'build\qa\rivals-0.12.0')
```
