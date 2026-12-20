# Testsortiment und Startbestand für die Tischlerei

**Stand 20. Dezember 2026 · Version 0.14.0**

**Bestätigt:** Schmied, Sägewerk und Schneider als Materialhändler; je drei verschiedene Waren im ersten Test. Eine Bibliothek bietet Wertverbesserungen und neue Rezepte. Bei einem Bibliotheksbesuch kann der Spieler einmal lernen und zusätzlich Rezepte kaufen (E-063 bis E-066). Fähigkeiten und gekaufte Rezepte gelten gemeinsam in beiden Welten (E-068).
**Umgesetzt in 0.3.0:** Die folgenden Materialnamen, Anfangspreise, Rezepte und Startwerte sind bestätigte Testdaten. Für neue Partien gilt seit 0.8.0 der unten beschriebene Warenstart. Formeln und Lernregeln: [Handelsregeln 0.3.0](handelsprototyp-0.3.md).

Für den Tischler liefern das Sägewerk Holz, der Schmied Nägel und der Schneider Stoffe für gepolsterte Möbel. Als Testaufbau erhält jede Welt diese drei Händler und eine Bibliothek neben dem eigenen Laden. Die drei Waren je Händler ergeben neun Materialsorten pro Welt und achtzehn insgesamt. Auf dem [Wochenmarkt](wochenmarkt.md) findest du außerdem seltene Waren.

## Händlerangebot in unserer Welt

Die Preise gelten anfangs je gekauftem Materialposten. Sie sind unabhängig von den Preisen der Fantasywelt.

| Händler | Material | Anfangspreis |
| --- | --- | --- |
| Sägewerk | Kiefernholz | 5 € |
| Sägewerk | Eichenholz | 10 € |
| Sägewerk | Buchenholz | 15 € |
| Schmied | Eisennägel | 3 € |
| Schmied | Stahlnägel | 6 € |
| Schmied | Edelstahlnägel | 12 € |
| Schneider | Leinen | 4 € |
| Schneider | Baumwollstoff | 7 € |
| Schneider | Samt | 15 € |

## Händlerangebot in der Fantasywelt

S bezeichnet Silber beziehungsweise Silbergroschen. Die besonderen Materialien sind reguläre Testmaterialien; ihre Namen allein machen sie nicht zu einmaligen Wochenmarkt-Materialien.

| Händler | Material | Anfangspreis |
| --- | --- | --- |
| Sägewerk | Fichtenholz | 4 S |
| Sägewerk | Eisenholz | 14 S |
| Sägewerk | Mondholz | 24 S |
| Schmied | Eisennägel | 4 S |
| Schmied | Magische Nägel | 10 S |
| Schmied | Runennägel | 18 S |
| Schneider | Wollstoff | 3 S |
| Schneider | Spinnenseide | 9 S |
| Schneider | Feenseide | 22 S |

Eichenholz für 10 Euro und magische Nägel für 10 Silber erhalten das bestätigte Küchenstuhlbeispiel. Die anderen Preise sind vorläufige Testwerte. Ein Material wird für die Kostenberechnung mit seiner Bezugswelt und Einkaufswährung geführt; Eisennägel aus beiden Welten besitzen deshalb getrennte Preisreferenzen.

Im ersten Test ist der aufgeführte Händler die eindeutige Preisquelle seiner Materialien. Spätere Änderungen dieses Preises verändern die laufenden Produktionskosten gemäß E-061. Händlerbestände sind unbegrenzt. Bei der Weltwahl ab Tag 8 werden die Preise der aktiven Welt nach dem festgelegten Wochenzyklus aktualisiert; die andere Welt behält ihren letzten Preisstand.

Materialbeiträge zur Qualität, besondere Eigenschaften, Wert je Welt und Chaoseinfluss werden mit den jeweiligen Formeln bestimmt. Der Einkaufspreis wird nicht als Qualitätszahl übernommen. Die Qualität hängt weiterhin auch von den Fähigkeiten beim Bau ab; bestehende Prototypen werden durch spätere Fähigkeitsverbesserungen nicht verändert.

## Bibliothek und Rezepte

Die Bibliothek ist ein eigener Ortsbesuch. **Bestätigt durch E-066:** Einmal lernen und zusätzlich Rezepte kaufen sind im selben Besuch möglich. Der eigene Laden verkauft an diesem Tag nicht. Fähigkeiten und Rezepte gelten gemeinsam in beiden Welten (E-068). Tischlern steigt kostenlos um eine Stufe bis 10. Analyse wird einmalig in der Fantasybibliothek statt Tischlern gelernt und ist anschließend in beiden eigenen Läden kostenlos nutzbar.

**Bestätigte Testrezepte:** Der Küchenstuhl mit Holz und Nägeln ist zu Beginn bekannt. Die Bibliotheken bieten sieben weitere Rezepte an. Die letzten vier sind seit 0.14.0 auch als Preise der [Handwerksfeste](handwerksfeste.md) erhältlich.

| Rezept | Materialgruppen | Kaufpreis in unserer Welt | Kaufpreis in der Fantasywelt |
| --- | --- | --- | --- |
| Beistelltisch | Holz + Nägel | 15 € | 12 S |
| Holztruhe | Holz + Nägel | 25 € | 20 S |
| Polsterstuhl | Holz + Nägel + Stoff | 35 € | 30 S |
| Bücherregal | 2 × Holz + Nägel | 30 € | 25 S |
| Schreibtisch | Holz + Nägel, ab Tischlerstufe 2 | 45 € | 38 S |
| Himmelbett | Holz + Nägel + 2 × Stoff | 80 € | 65 S |
| Schaukelstuhl | Holz + Nägel + Stoff | 55 € | 45 S |

Jede Materialgruppe steht für einen Posten, beim Regal und beim Bett sind es zwei Posten derselben Holz- bzw. Stoffsorte. Der Polsterstuhl ermöglicht es, auch die Waren des Schneiders im Test zu verwenden. Rezeptkäufe sind eigene Ausgaben und werden nicht als Materialkosten pro verkauftem Möbelstück wiederholt. Ein gekauftes Rezept gilt in beiden Welten und benötigt dort keine zweite Freischaltung (E-068). Es ist unmittelbar nach dem Kauf bekannt und beim nächsten eigenen Ladenbesuch nutzbar.

## Omas Erbe seit 0.8.0

Neue Partien beginnen auf allen vier Schwierigkeitsstufen mit **0 € und 0 Silbergroschen**. Beide Auslagen sind leer. Im gemeinsamen Lager liegen zwei fertige Küchenstühle und die folgenden zusätzlichen Materialposten (E-094).

| Herkunft | Fertiger Küchenstuhl | Lose Rohstoffe im Lager | Omas letzter Preis pro Stuhl |
| --- | --- | --- | ---: |
| Unsere Welt | Kiefernholz und hiesige Eisennägel | 1 Posten Kiefernholz und 1 Posten hiesige Eisennägel | 20 € |
| Fantasywelt | Fichtenholz und örtliche Eisennägel | 1 Posten Fichtenholz und 1 Posten örtliche Eisennägel | 15 Silbergroschen |

Beide Welten beginnen an Tag 1. Das Küchenstuhlrezept ist bekannt, Tischlern startet auf Stufe 1. Omas Preise aus dem Brief dienen als Orientierung. Der Spieler wählt selbst, wo und zu welchem Preis er die beiden Exemplare ausstellt.

**Beispiel für die ersten Verkäufe.** Wer in jeder Welt am ersten Tag den eigenen Laden besucht und nur den jeweiligen heimischen Stuhl zu Omas Preis anbietet, verkauft bei leerer Kasse das Ausstellungsstück selbst (E-051). Danach liegen 20 € und 15 Silbergroschen in den Kassen. Aus den übrigen Rohstoffen lässt sich je ein neuer Stuhl bauen. Bei Materialkosten von 8 € beziehungsweise 8 Silbergroschen reichen die Kassen nun für zwei zusätzliche Verkäufe in unserer Welt und einen in der Fantasywelt. Nach dieser zweiten Verkaufsrunde sind 44 € und 22 Silbergroschen verfügbar. Beide neuen Ausstellungsstücke bleiben erhalten.

Die drei Schwierigkeitsstufen unterscheiden sich in der Höhe der [Schulden](spielstart-und-geschichte.md). Die Waren und Anfangspreise bleiben gleich.

## Startzustand für die erste Rechenprüfung

**Historischer Teststart bis 0.7.1.** Die folgenden Werte aus E-073 bleiben die Grundlage der ursprünglichen Küchenstuhlrechnung.

| Zustand | Testwert |
| --- | --- |
| Eurobestand | 100 € |
| Fantasygeld | 100 S |
| Gemeinsames Lager | Leer |
| Beide Auslagen | Leer |
| Bekanntes Rezept | Küchenstuhl = Holz + Nägel; gemeinsamer Rezeptstand für beide Welten |
| Tischlerfähigkeit | Tischlern: Stufe 1, kostenlos bis 10 steigerbar; +2 Qualitätspunkte je Stufe über 1 |
| Tageszähler | Beide Welten beginnen bei Tag 1; nur die besuchte Welt schreitet voran |

Damit lässt sich das bestätigte Küchenstuhlbeispiel unverändert reproduzieren. Ein zweiter Test kauft das Polsterstuhlrezept und einen Stoff, baut einen neuen Prototyp und prüft dessen Eigenschaften. Ein Bibliotheksbesuch mit Lernfortschritt prüft, dass danach gebaute Prototypen in beiden Welten den verbesserten gemeinsamen Fähigkeitsstand verwenden und bereits vorhandene ihre Qualität behalten. Ein Weltwechsel zu Beginn einer späteren Runde benötigt weder Geld noch einen zusätzlichen Tag (E-067); der gemeinsame Rezeptstand bleibt dabei erhalten.

## Verbleibende Festlegungen

Die [Handelsregeln 0.3.0](handelsprototyp-0.3.md) beschreiben die Rechenprobe. Die endgültige Balance der Forderungen für den Warenstart bleibt zu prüfen.

Grundlagen: [Handwerk und Herstellung](handwerk-und-herstellung.md), [Herstellung und Verkauf mit Kostenrechnung](herstellungs-kosten-verkaufsregeln.md), [Spielablauf](spielablauf.md), [Roadmap](roadmap.md) und [Entscheidungen](entscheidungen.md). Zugehörige Fragen: F-11, F-20, F-24, F-26, F-30, F-33 und F-37 in [Offene Fragen](offene-fragen.md).
