# Spielenden

**Stand:** 31. Oktober 2026  
**Status:** Vier Endtypen bestätigt durch E-031. Das Chaosende bei Weltchaos 100 ist in 0.7.0 umgesetzt (E-092). Die Schuldenenden und eine mögliche Erweiterung nach dem guten Ende (I-069) folgen später.

## Vier Enden

| Nr. | Bedingung | Ergebnis |
| --- | --- | --- |
| 1 | Der globale Chaoswert mindestens einer Welt erreicht 100. | Die gesamte Partie endet vorzeitig mit Game Over. |
| 2 | Beide Schulden können beim jeweiligen fälligen Gläubigerbesuch nicht bezahlt werden. | Game Over. |
| 3 | Genau eine Schuld wird bezahlt; die andere bleibt nach Fälligkeit unbezahlt. | Gewonnen. Der Spieler bleibt in der Welt, in der er die Schuld begleichen konnte. |
| 4 | Beide Schulden werden beglichen. | Das gute Ende. Eine Fortsetzung mit einer neuen Aufgabe ist denkbar. |

Das Chaosende kann vor den abschließenden Gläubigerbesuchen eintreten. Jede Welt hat weiterhin einen eigenen geheimen Chaoswert. Seit 0.6.0 ist die Obergrenze 100 bestätigt und technisch begrenzt (E-089). Seit 0.7.0 beendet Weltchaos 100 in einer beliebigen Welt die gesamte Partie. Angebotschaos 100 allein reicht dafür nicht.

## Ablauf des Chaosendes in 0.7.0

Der letzte aktive Tag wird vollständig abgerechnet: Ereigniswirkung, Verkäufe, Gewöhnung, Händlerreaktionen und Welttag werden wie bisher genau einmal vorbereitet und nach Ereignisbestätigung gemeinsam gespeichert. Der Spieler sieht anschließend den Tagesbericht mit dem Hinweis, dass die Partie beendet ist. **Zum Spielende** führt zum **Game Over**; eine weitere Runde ist gesperrt. Eine Ankündigung des nächsten Tages entfällt.

Der Endbildschirm nennt die betroffene Welt und erklärt, dass die entstandene Unruhe den Weiterbetrieb des Geschäfts unmöglich gemacht hat. Sind in einem geladenen Stand beide Welten betroffen, werden beide genannt. Verborgene Chaoswerte bleiben verborgen. **Zum Hauptmenü** ist anfangs fokussiert; **Neues Spiel** verwendet die bestehende Bestätigung zum Ersetzen des Spielstands. Escape und Verlassen des gespeicherten Endes benötigen keine Tagesabbruchbestätigung.

Im Hauptmenü heißt **Fortsetzen** bei einer verlorenen Partie **Spielende ansehen**. Laden führt direkt zum Endbildschirm, ohne Tagesfortschreibung oder Erholung. Das gilt auch für kompatible ältere Spielstände, die bereits Weltchaos 100 enthalten. Speicherformat 5 bleibt unverändert: Der Endzustand wird zentral aus den gespeicherten Weltchaoswerten abgeleitet.

Bei Speicherfehlern bleiben die Ereignisphase und der vorherige gültige Stand erhalten. Erneutes Speichern übernimmt denselben vorbereiteten Abschluss ohne doppelte Auswirkungen. Ein noch ungespeicherter Tag kann weiterhin verworfen werden; ein erfolgreich gespeichertes Chaosende lässt sich nicht durch Fortsetzen oder Weltwechsel umgehen.

## Zahlungsergebnisse beider Welten

Die Gläubiger erscheinen in jeder Welt an Tag 1 und kommen genau 365 Tage später an Tag 366 zurück. Vorzeitige Tilgung ist ausgeschlossen. Bei Nichtzahlung nehmen sie den betroffenen Laden auseinander (E-029).

**Folgerung aus den Endbedingungen:** Die drei Schuldenenden beziehen sich auf die endgültigen Ergebnisse beider Forderungen. Solange der fällige Besuch in einer Welt noch aussteht, ist deren Ergebnis offen. Eine noch nicht fällige Schuld zählt damit nicht als gescheiterte Zahlung. Die Ergebnisse können wegen der nur in der aktiven Welt vergehenden Zeit nacheinander feststehen.

## Mögliche Fortsetzung

Beide bezahlten Schulden ergeben das gute Ende. Darüber hinaus könnte das Spiel mit einer neuen Aufgabe weitergehen. Diese Fortsetzung ist eine Option; Aufgabe, Umfang und weitere Ziele sind noch nicht festgelegt. Sie ist keine zusätzliche Voraussetzung für das gute Ende.

## Noch auszuarbeiten

Die Darstellung der Schuldenenden und der Übergang bei zeitversetzten Gläubigerterminen bleiben offen. Ebenso offen ist, wie das Auseinandernehmen eines Ladens spielerisch dargestellt wird. Der Chaosgrenzwert und sein Spielende-Übergang sind geklärt und umgesetzt.

Grundlagen: I-068 und I-069 in der [Ideensammlung](ideensammlung.md), E-031 in den [Entscheidungen](entscheidungen.md). Verknüpft mit [Spielstart und Geschichte](spielstart-und-geschichte.md), [Chaoswert](chaoswert.md), [Spielablauf](spielablauf.md) und F-29 in [Offene Fragen](offene-fragen.md).
