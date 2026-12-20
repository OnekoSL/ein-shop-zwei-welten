# Gäste der anderen Welt

**Stand 0.15.0** · Im Fantasyladen kommen vier neue Gäste vorbei. Wähle die Figur in der Werkstatt oder öffne **Gäste**. Dort siehst du auch an ruhigen Tagen die nächsten Besuche und deine vereinbarten Lieferungen.

## Einander verstehen

Zuerst hörst du nur einzelne Laute. Lerne bei einem Besuch in der **Fantasybibliothek** die Fähigkeit **Kommunikation**. Eine Lektion genügt für alle vier Gäste. Du kannst sie gleich am ersten Tag wählen. Wie beim Tischlern oder bei der Analyse ist damit die Lektion für diesen Bibliotheksbesuch verbraucht.

Besuch gibt es am zweiten und fünften Tag jeder Fantasywoche. Für jeden Gast wiederholt sich der Termin nach 14 örtlichen Tagen. Inzwischen kannst du beliebig viele Tage in unserer Welt verbringen. Die bisherigen [Stammgäste](spielablauf.md#freiwilliger-besuch-von-stammgästen) behalten ihre eigenen Termine.

| Gast | Erste Termine | Gesprächsthema | Wunsch |
| --- | --- | --- | --- |
| Fenja, Fuchsmenschin | 2, 16, 30 | Wie bekommt man Fuchshaare aus dem Bezug? | Polsterstuhl mit Samt |
| Borin, Zwerg | 5, 19, 33 | Welcher Nagel übersteht die Probe der Schmiede? | Holztruhe mit Edelstahlnägeln |
| Aelira, Elfe | 9, 23, 37 | Was verraten die Jahresringe einer Eiche? | Bücherregal aus Eiche |
| Lumi, Irrlicht | 12, 26, 40 | Wer singt zur Ladenglocke die zweite Stimme? | Beistelltisch mit Runennägeln |

![Borin begutachtet ein Werkstück im Sommer](bilder/39-sommertag.png)

## Was deine Antwort verändert

In jedem Gespräch kannst du zwischen zwei Antworten wählen oder die Frage offenlassen. Wenn du heute zum Schmied gehst oder das Gespräch aufschiebst, greift der Gast beim nächsten Besuch die offene Frage wieder auf. Eine Antwort kostet im Laden keinen zusätzlichen Tag.

Beim ersten Gespräch lernt ihr euch kennen. Erzählst du Borin etwa vom Salzbad, berichtet er beim nächsten Mal vom Rostversuch. Fragst du nach der Zwergenprobe, erfährst du stattdessen, wie sein Hammer die Belastungsprobe überstanden hat. Im zweiten Gespräch kannst du enger mit dem Gast zusammenarbeiten oder ihm mehr Raum lassen. Die Entscheidung verändert die Begrüßung bei späteren Besuchen. Unter **Gäste** siehst du, wie vertraut ihr miteinander seid.

Schon nach der ersten Antwort kannst du über eine [Maßanfertigung](massanfertigungen.md) sprechen. Du kannst auch bei einem späteren Besuch ein Angebot machen. Ein eingehaltenes Versprechen und gute Arbeit stärken die Bindung. Enttäuschende Qualität oder ein verpasster Termin kosten Vertrauen. Das Gespräch allein ändert weder die Kassen noch Nachfrage, Ansehen oder Chaos.

Lumi hat nach der Reparatur der Messingschwalbe noch etwas zu erzählen. Diese Begegnung erhält eine eigene Seite in [Omas Werkstattbuch](werkstattbuch.md#der-erste-besucher).

## Speichern und prüfen

Ab Format 13 bleiben beantwortete Fragen, Besuchstage und Bindungen mit dem Tagesabschluss erhalten. Ältere Spielstände übernehmen die örtlichen Tage. Kommunikation bleibt zunächst unbekannt und die vier Geschichten beginnen beim nächsten passenden Besuch. Eine bereits reparierte Laterne bleibt erhalten.

[qa_spirits.gd](../tools/qa_spirits.gd) spielt beide Gesprächswege mit allen vier Gästen, überprüft die Besuchertermine des Jahres und testet den Reiter **Gäste** mit schmaler Ansicht. Für beide Varianten der neuen Buchseite braucht die Prüfung zusätzlich einen Spielstand aus [qa_journal.gd](../tools/qa_journal.gd). Sie arbeitet mit einer Kopie und prüft dabei den Übergang von Format 12. Einzelne Grenzfälle wie ein verfälschter Besuchstag werden an getrennten Zustandskopien geprüft.

```powershell
$godot = (Resolve-Path .\.tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe).Path
$journal = (Resolve-Path .\tools\qa_journal.gd).Path
$guests = (Resolve-Path .\tools\qa_spirits.gd).Path
$out = Join-Path (Get-Location) 'build\qa\journal-0.15.0'
& $godot --headless --path game --script $journal -- $out
$save = Get-ChildItem "$out\run-*\lantern-show\savegame.json" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
& $godot --headless --path game --script $guests -- (Join-Path (Get-Location) 'build\qa\guests-0.15.0') $save.FullName
```
