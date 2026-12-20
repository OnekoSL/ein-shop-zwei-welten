# Maßanfertigungen für die vier Gäste

**Stand 0.15.0 vom 20. Dezember 2026.** Fenja, Borin, Aelira und Lumi haben je einen persönlichen Wunsch. Du bestimmst Lieferzeit, Preis und die übrigen Materialien des Möbelstücks. Ein Beispiel für eine gemeinsame Lieferung aller vier Stücke findest du in der [Jahresrechnung](gewinnobergrenze.md#passen-vier-maßanfertigungen-in-den-jahresplan).

## Das erste Angebot

Lerne in der Fantasybibliothek **Kommunikation**. Öffne bei einem Besuch im Fantasyladen den Reiter **Gäste** und sprich mit der Person. Nach der ersten Antwort kannst du schon ein Angebot machen. Du kannst dir auch Zeit lassen. Solange du nichts vereinbart hast, kommt der Wunsch beim nächsten Besuch wieder. Die Termine und Gespräche sind unter [Gäste der anderen Welt](gaeste-der-anderen-welt.md) beschrieben.

Für eine Vereinbarung musst du das Rezept kennen. Die benötigten Materialien dürfen noch fehlen. Jedes Möbel hat eine feste Zutat. Für die anderen Gruppen kannst du auch Beschläge, Stoffe oder Holz vom Wochenmarkt wählen.

| Gast | Wunsch | Feste Zutat | Wo du sie bekommst |
| --- | --- | --- | --- |
| Fenja | Fein gepolsterter Polsterstuhl | 1 × Samt | Schneider unserer Welt |
| Borin | Besonders robuste Holztruhe | 1 × Edelstahlnägel | Schmied unserer Welt |
| Aelira | Sorgfältig gefügtes Bücherregal | 2 × Eichenholz | Sägewerk unserer Welt |
| Lumi | Standfester Beistelltisch | 1 × Runennägel | Schmied der Fantasywelt |

## Frist und Preis vereinbaren

Wähle drei, sieben oder 14 zusätzliche Tage und gib deinen Preis in Silber ein. Ein Angebot von `95,50` bedeutet 95 Silbergroschen und 50 Pfennig. Der Gast reagiert auf deinen Vorschlag. Ein zu hoher Preis lässt sich korrigieren, ohne die Bindung zu belasten. Erst **Preis und Liefertermin vereinbaren** schließt den Vertrag ab. Es gibt keinen Vorschuss.

| Gast | Bis zu 3 Tage | Bis zu 7 Tage | Bis zu 14 Tage |
| --- | ---: | ---: | ---: |
| Fenja | 120 S | 108 S | 96 S |
| Borin | 160 S | 144 S | 128 S |
| Aelira | 140 S | 126 S | 112 S |
| Lumi | 100 S | 90 S | 80 S |

Die Tabelle nennt die Höchstpreise. Mit einem kürzeren Lieferfenster ist mehr möglich. Entscheidest du dich für ein längeres Fenster, bleibt dein vereinbarter Preis auch bei früher Lieferung gleich.

Nur der Kalender der Fantasywelt zählt. Eine Vereinbarung an Tag 5 mit drei Tagen Frist gilt **bis einschließlich Tag 8**. Einkaufswege in unserer Welt kosten keinen Tag in der Fantasywelt. Dort braucht die Übergabe einen eigenen Ladenbesuch. Bei Omas Erbe werden nur Termine bis Tag 365 angeboten.

## Herstellen und übergeben

1. Öffne den Auftrag unter **Gäste**. Über **Zur Herstellung** kannst du das Rezept und die verfügbare Wunschzutat vorauswählen. Auch ein bereits fertiges Möbel im gemeinsamen Lager kann passen.
2. Wähle das konkrete Stück. Möbel in der Auslage oder am Stand stehen für eine Lieferung erst zur Verfügung, wenn sie wieder im Lager liegen. Eine falsche Möbelart oder fehlende Wunschzutat schließt das Stück aus.
3. Lies die Einschätzung vor der Übergabe. Wenn die Verarbeitung noch nicht reicht, kannst du mit besseren Zutaten oder nach einer weiteren Tischlerstufe ein neues Exemplar bauen. Die Qualität bestehender Stücke ändert sich beim Lernen nicht.
4. Liefere im **Fantasyladen**. Der Gast muss an diesem Tag nicht persönlich anwesend sein. Mehrere Aufträge dürfen parallel laufen und am selben Tag fertig werden. Jedes Stück kann nur einmal übergeben werden.

| Ergebnis | Auszahlung | Persönliche Bindung | Händleransehen in der Fantasywelt |
| --- | ---: | ---: | ---: |
| Wunsch erfüllt | Vereinbarter Preis | +1 | +1 |
| Passendes Möbel mit zu geringer Qualität bewusst abgegeben | Halber Preis, auf volle Pfennig aufgerundet | −1 | −1 |
| Frist verpasst | Keine | −1 | −2 |

Die Werte bleiben innerhalb ihrer Grenzen. Eine Enttäuschung oder ein Fristversäumnis unterbricht die Folge fairer Handelstage. Ein ungenutztes Angebot bleibt folgenlos. Ein einmal vereinbarter Auftrag endet endgültig mit der Übergabe oder mit Ablauf der Frist. Bei einer verpassten Frist bleibt das Möbel im Lager.

Die Zahlung steht sofort in der Fantasykasse und wird als Auftrag im Geschäftsbuch erfasst. Eine besonders ungewöhnliche Übergabe kann am selben Tag Aufmerksamkeit erregen. Die Gästeaufträge belegen keinen Auslagenplatz und lösen keine Nachproduktion aus.

## Prüfungen

[qa_custom_orders.gd](../tools/qa_custom_orders.gd) spielt unter anderem Preisänderung, fristgerechte Übergabe, Enttäuschung, Verspätung, Weltwechsel und eine wiederholte Speicherung nach einem Schreibfehler durch. Der Test erwartet einen eigenen Ausgabeordner. Die vier vollständigen Jahrespartien laufen mit [qa_balance.gd](../tools/qa_balance.gd) und der Option `--custom`.

```powershell
$godot = (Resolve-Path .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe).Path
$ausgabe = Join-Path (Get-Location) 'build\qa\massanfertigungen-0.15.0'
& $godot --headless --path game --script (Resolve-Path .\tools\qa_custom_orders.gd).Path -- $ausgabe
& $godot --headless --path game --script (Resolve-Path .\tools\qa_balance.gd).Path -- $ausgabe --custom
```
