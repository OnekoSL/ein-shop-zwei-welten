Ein Shop, zwei Welten — Prototyp 0.7.1

Den gesamten ZIP-Inhalt entpacken und EinShopZweiWelten.exe starten.
Die EXE, die PCK-Datei und alle weiteren Exportdateien zusammen lassen.
Ein Godot-Editor ist zum Spielen nicht erforderlich.

Bedienung
  Maus: Schaltflaechen anklicken.
  Tab / Umschalt+Tab: Schaltflaeche wechseln.
  Enter / Leertaste: Gewaehlte Schaltflaeche ausloesen.
  Escape: Zum Hauptmenue; ein begonnener Tag wird erst nach Rueckfrage verworfen.
  Beenden oder Fensterschliessen: Anwendung schliessen; ggf. mit Rueckfrage.

Welt waehlen, ein Gebaeude auswaehlen, Betreten, Runde beenden,
Ereignis bestaetigen und Tagesabschluss ansehen. Nur die besuchte Welt altert.
Auf der Stadtkarte stehen Welt, Tag, Ortsauswahl und Betreten links;
rechts sind die fuenf Gebaeude auswaehlbar.
Beide Welten haben fuenf Orte. Saegewerk, Schmied und Schneider verkaufen
je drei Materialien ins gemeinsame Lager. Preise aendern sich ab Tag 8 woechentlich.
Unverbaute Rohstoffe kauft der urspruengliche Haendler zurueck. Waehle die
Menge und pruefe den Erloes vor dem Klick auf Verkaufen. Du erhaeltst
50 % des festen Basispreises in der Einkaufswaehrung. Wochenpreise und
Haendleraufschlaege aendern diesen Betrag nicht. Zwei Posten Kiefernholz
bringen beispielsweise 5 Euro. Das Geld ist im selben Besuch verfuegbar.
In der Bibliothek einmal kostenlos lernen und zusaetzlich Rezepte kaufen.
Analyse wird in der Fantasybibliothek statt Tischlern gelernt.

Im eigenen Laden: Herstellen, Lager, Auslage und Markt.
Ueberschrift und Navigation stehen links, Waren und Formulare rechts.
Runde beenden und Zum Hauptmenue bleiben unten in der linken Spalte erreichbar.
Ein Rezept und vorhandene Materialien waehlen, einen Prototyp herstellen,
dann auf einem der drei Auslagenplaetze ausstellen und einen Preis eingeben.
Preise in Euro bzw. Silber, mit Komma oder Punkt und bis zu zwei Nachkommastellen.
Die Waehrung bleibt direkt neben jedem Preisfeld sichtbar.
Bei einem bestehenden Angebot gilt der neue Preis erst nach Preis setzen.
Bis dahin zeigt ein Hinweis den gueltigen Stueckpreis.
Ruecknahme und Platzwechsel erfolgen ueber das Lager.
Analyse zeigt an untersuchten Exemplaren die Werte beider Welten.
Lange Ansichten mit Mausrad oder fokussiertem Scrollbereich und Pfeiltasten lesen.

Nur beim eigenen Ladenbesuch wird verkauft. Alle Plaetze teilen das Geld vor
der Abrechnung; saemtliche Einnahmen werden erst danach gutgeschrieben.
Normale Verkaeufe behalten den Prototyp. Bei Nachfrage ohne Geld fuer ein
weiteres Stueck wird der Prototyp selbst verkauft. Der Tagesabschluss zeigt
den abgerechneten Stueckpreis, Nachfrage, Limit, Finanzierung, Kosten und
Erloes. Die Tagesbilanz zeigt Anfangsbestand, Aenderung und Endbestand
getrennt nach Waehrung. Sie enthaelt auch Einkaeufe und Rohstoffverkaeufe.

Ungewoehnliche Waren in der Auslage koennen Unruhe ausloesen, auch ohne Verkauf.
Die beiden Welten reagieren unterschiedlich auf die verwendeten Materialien.
Laenger ausgestellte Waren werden vertrauter. Bereits entstandenes Misstrauen
klingt bei ruhigeren Angeboten langsam ab. Massvolle Aufmerksamkeit lockt
zusaetzliche Interessenten an. Ereignisse koennen Kunden abschrecken oder einen Verkaufstag
zum Erliegen bringen. Die Zahlen hinter diesen Reaktionen bleiben verborgen.
Die Auslage bleibt auch an Einkaufstagen sichtbar; die andere Welt pausiert.
Bei den Materialhaendlern erklaert Ueber die Lage sprechen die aktuelle Stimmung.

Dumpingpreise veraergern die oertlichen Haendler: mindestens 20 Prozent unter
Produktwert oder unter den Kosten vergleichbarer lokaler Materialien.
Wiederholte Billigangebote an eigenen Ladenbesuchen verteuern die dafuer
benoetigten lokalen Rohstoffe. Tagesbericht und Haendler weisen darauf hin.
Aufschlaege gelten ab dem naechsten aktiven Tag der betreffenden Welt.

Bei zu grosser Unruhe endet die gesamte Partie. Zuerst wird der letzte Tag
abgerechnet und gespeichert. Im Bericht fuehrt Zum Spielende zum Game Over.
Die betroffene Welt wird genannt; interne Chaoszahlen bleiben verborgen.
Zum Hauptmenue oder Neues Spiel stehen zur Wahl. Ein neues Spiel ersetzt den
bisherigen Stand erst nach Bestaetigung. Spielende ansehen oeffnet im Hauptmenue
das gespeicherte Ende. Das gilt auch fuer bereits verlorene aeltere Spielstaende.

Speichern
  Eine Partie; automatische Speicherung beim Neustart einer Partie und Tagesabschluss.
  Fortsetzen beginnt an der Weltwahl nach dem letzten abgeschlossenen Tag.
  Bei einer verlorenen Partie oeffnet Spielende ansehen direkt das Game Over.
  Neues Spiel ersetzt den bisherigen Stand nach Bestaetigung.
  Speicherort: %APPDATA%\Godot\app_userdata\Ein Shop, zwei Welten\savegame.json
  Die Datei .bak enthaelt die vorherige gueltige Sicherung.
  Bei beschaedigtem Stand kann diese im Hauptmenue wiederhergestellt werden.
  Bei Speicherfehlern erneut versuchen oder den ungespeicherten Tag verwerfen.
  Verwerfen nimmt auch Einkaeufe, Lernen, Bauten, Analyse und Auslagenwechsel zurueck.
  Spielstaende aus 0.2.0 bis 0.5.0 werden beim Laden migriert und erst beim Speichern ersetzt.
  Spielstaende aus 0.6.0 und 0.7.0 verwenden bereits das aktuelle Format 5.

Das Fenster ist frei vergroesserbar; Mindestgroesse 960 x 540.

Godot 4.7.2 Standard, Windows x86_64, Compatibility-Renderer.
Die Godot-Lizenz und Hinweise auf enthaltene Drittkomponenten liegen bei.
