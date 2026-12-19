# Spielenden

**Stand:** 19. Dezember 2026  
**Stand der Umsetzung in 0.8.0.** Die vier Endtypen aus E-031 sind über das Chaosende (E-092) und die Abrechnung beider Welten (E-096 und E-097) erreichbar.

## Vier Enden

| Nr. | Bedingung | Ergebnis |
| --- | --- | --- |
| 1 | Der globale Chaoswert mindestens einer Welt erreicht 100. | Die gesamte Partie endet vorzeitig mit Game Over. |
| 2 | Beide Schulden können beim jeweiligen fälligen Gläubigerbesuch nicht bezahlt werden. | Game Over. |
| 3 | Eine Schuld ist bezahlt. Die andere Zahlung scheitert oder der Spieler gibt die noch offene Welt ausdrücklich auf. | Teilerfolg. Der Spieler bleibt in der Welt, in der er die Schuld begleichen konnte. |
| 4 | Beide Schulden werden beglichen. | Das gute Ende. Eine Fortsetzung mit einer neuen Aufgabe ist denkbar. |

Das Chaosende kann vor den abschließenden Gläubigerbesuchen eintreten. Jede Welt hat weiterhin einen eigenen geheimen Chaoswert. Seit 0.6.0 ist die Obergrenze 100 bestätigt und technisch begrenzt (E-089). Seit 0.7.0 beendet Weltchaos 100 in einer beliebigen Welt die gesamte Partie. Angebotschaos 100 allein reicht dafür nicht.

## Ablauf des Chaosendes seit 0.7.0

Der letzte aktive Tag wird vollständig abgerechnet: Ereigniswirkung, Verkäufe, Gewöhnung, Händlerreaktionen und Welttag werden wie bisher genau einmal vorbereitet und nach Ereignisbestätigung gemeinsam gespeichert. Der Spieler sieht anschließend den Tagesbericht mit dem Hinweis, dass die Partie beendet ist. **Zum Spielende** führt zum **Game Over**; eine weitere Runde ist gesperrt. Eine Ankündigung des nächsten Tages entfällt.

Der Endbildschirm nennt die betroffene Welt und erklärt, dass die entstandene Unruhe den Weiterbetrieb des Geschäfts unmöglich gemacht hat. Sind in einem geladenen Stand beide Welten betroffen, werden beide genannt. Verborgene Chaoswerte bleiben verborgen. **Zum Hauptmenü** ist anfangs fokussiert; **Neues Spiel** verwendet die bestehende Bestätigung zum Ersetzen des Spielstands. Escape und Verlassen des gespeicherten Endes benötigen keine Tagesabbruchbestätigung.

Bei jeder beendeten Partie erscheint im Hauptmenü **Spielende ansehen**. Laden führt direkt zum Endbildschirm, ohne Tagesfortschreibung oder Erholung. Das gilt auch für kompatible ältere Spielstände, die bereits Weltchaos 100 enthalten. Das Chaosende hat Vorrang vor den Schuldenenden. Es gilt auch für das freie Spiel aus älteren Spielständen.

Bei Speicherfehlern bleiben die Ereignisphase und der vorherige gültige Stand erhalten. Erneutes Speichern übernimmt denselben vorbereiteten Abschluss ohne doppelte Auswirkungen. Ein noch ungespeicherter Tag kann weiterhin verworfen werden; ein erfolgreich gespeichertes Chaosende lässt sich nicht durch Fortsetzen oder Weltwechsel umgehen.

## Zahlungsergebnisse beider Welten

Jede Welt zählt ihre eigenen Tage. Die Forderung erscheint am Ende des lokalen Tags 1 zusätzlich zum normalen Tagesereignis. Beim Betreten dieser Welt an Tag 366 erfolgt die Abrechnung vor dem nächsten Ortsbesuch. Tag 365 war damit die letzte Gelegenheit, dort Geld zu verdienen. Vorzeitige Tilgung ist ausgeschlossen.

| Ergebnis der ersten Abrechnung | Folgen für den Laden | Wie geht es weiter? |
| --- | --- | --- |
| Geld reicht | Die Gläubiger nehmen den geforderten Betrag. Die Auslage verbleibt im geschlossenen Laden. | Der Spieler kann den Teilerfolg wählen oder in der anderen Welt weiterspielen. |
| Geld reicht nicht | Die Gläubiger zerstören den Laden samt den ausgestellten Exemplaren. Einen Teilbetrag ziehen sie nicht ein. | Die andere Welt bleibt spielbar. Eine Zahlung dort ermöglicht noch den Teilerfolg. |

In der abgerechneten Welt gibt es keine weiteren Ortsbesuche oder Umsätze. Die Waren im gemeinsamen Lager und die verbleibenden Geldbestände bleiben verfügbar. Ein Exemplar aus der Auslage der geschlossenen Welt liegt weiterhin außerhalb des gemeinsamen Lagers.

## Teilerfolg wählen oder weiterspielen

Ist die erste Forderung bei Fälligkeit gedeckt, kann der Spieler **Für immer hierbleiben** wählen. Bestätigt er die endgültige Aufgabe der anderen Welt, endet die Partie mit einem Teilerfolg. Die dort noch offene Forderung zählt bis zu dieser Entscheidung weder als bezahlt noch als gescheitert.

Mit **Weiter zur Weltwahl** bleibt die zweite Welt spielbar. Solange ihre Abrechnung aussteht, führt **Zurückkehren** bei der geretteten Welt erneut zur Entscheidung über den Teilerfolg. Dabei wird die bereits bezahlte Summe kein zweites Mal abgezogen und es beginnt kein weiterer Handelstag. Scheitert die erste Zahlung, steht diese freiwillige Entscheidung nicht zur Verfügung.

Nach der zweiten Abrechnung zeigt der Endbildschirm beide Beträge und Ergebnisse. Zwei Zahlungen ergeben das gute Ende, eine Zahlung den Teilerfolg und zwei gescheiterte Zahlungen das Game Over. Ein bereits erreichtes Chaosende beendet die gesamte Partie auch dann, wenn die erste Forderung bezahlt war.

## Mögliche Fortsetzung

Beide bezahlten Schulden ergeben das gute Ende. Darüber hinaus könnte das Spiel mit einer neuen Aufgabe weitergehen. Diese Fortsetzung ist eine Option; Aufgabe, Umfang und weitere Ziele sind noch nicht festgelegt. Sie ist keine zusätzliche Voraussetzung für das gute Ende.

Grundlagen: I-068 und I-069 in der [Ideensammlung](ideensammlung.md), E-031, E-092, E-096 und E-097 in den [Entscheidungen](entscheidungen.md). Verknüpft mit [Spielstart und Geschichte](spielstart-und-geschichte.md), [Chaoswert](chaoswert.md), [Spielablauf](spielablauf.md) und F-29 in [Offene Fragen](offene-fragen.md).
