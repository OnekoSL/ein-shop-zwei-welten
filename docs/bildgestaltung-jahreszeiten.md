# Jahreszeiten und Tischlereien

**Version 0.12.0 · 20. Dezember 2026**

## Stadtbilder

Für beide Städte gibt es vier Ansichten. Grundlage sind die leicht isometrischen [Stadtbilder aus 0.9.0](bildgestaltung.md). In unserer Welt zeigt das Original den Sommer, in der Fantasywelt den Frühling. Die sechs weiteren Illustrationen wurden mit Imagegen aus der jeweils passenden Vorlage erstellt.

| Jahreszeit | Unsere Welt | Fantasywelt |
| --- | --- | --- |
| Frühling | [Blüten am Fluss](../game/assets/stadt-alltag-fruehling.png) | [Blüten und Kristalle](../game/assets/stadt-magie.png) |
| Sommer | [Grüne Ufer](../game/assets/stadt-alltag.png) | [Licht am Wasser](../game/assets/stadt-magie-sommer.png) |
| Herbst | [Buntes Laub](../game/assets/stadt-alltag-herbst.png) | [Laternen und Ahorn](../game/assets/stadt-magie-herbst.png) |
| Winter | [Verschneites Tal](../game/assets/stadt-alltag-winter.png) | [Nacht der Wintersterne](../game/assets/stadt-magie-winter.png) |

[CityMap](../game/scripts/city_map.gd) wählt die Textur über Welt und aktiven Welttag. Die fünf Türen bleiben an denselben Positionen. Die Brücke verbindet das obere und untere Ufer über den Fluss. Tageswahl, Maus und Tastatur nutzen dieselben Ortsflächen für alle Jahreszeiten. Blüten, Lichtpunkte, Blätter oder Flocken zeichnet die Spieloberfläche unabhängig vom Partiezufall.

### Gemeinsame Bildvorgabe

> Use case: illustration-story. EDIT this exact 3:2 landscape image for a seasonal version of our anime game. Keep frame, camera, scale, silhouette and exact location of ALL FIVE buildings, their door positions, forge, awning, water wheel, and all paths pixel-aligned with the original. Preserve ONE wooden footbridge centered vertically spanning from bank to bank ACROSS THE HORIZONTAL BLUE RIVER exactly as shown, above the water, linked to paths at both ends. Change ONLY seasonal decoration, foliage and lighting. Keep crisp hand-painted Japanese isekai anime details. No typography, letters, UI, borders, new structures or figures.

### Ergänzungen für die einzelnen Ansichten

**stadt-alltag-fruehling.png**

> Change summer into the first exuberant spring blossoms. Soft fresh green birch leaves, pale pink and white cherry blossom crowns, a few wind-blown petals, bright tulips, daffodils, pastel morning sun. Very distinctly spring, pink-white along both riverbanks.

**stadt-magie-sommer.png**

> Change spring into midsummer enchanted blue hour. Replace all pink blossoms with lush emerald leafy summer trees, deep turquoise forest, masses of blue hydrangeas, golden sunflowers, golden fireflies and floating green lily pads with cream water lilies. Sparkling tranquil summer, lanterns and rich blues.

**stadt-alltag-herbst.png**

> Change summer into a vivid late October autumn harvest. Glowing burnt orange, bronze, golden and red maple tree crowns, bright red Virginia creeper, fallen autumn leaves, small groups of orange pumpkins and an apple basket in corners, honey-toned low sunlight. Cozy Bavarian autumn.

**stadt-magie-herbst.png**

> Change spring into an enchanted late autumn evening with fiery red maples, golden and bronze autumn leaves drifting, contrasting with intense midnight violet forest, glowing blue crystals, warm orange pumpkins and lanterns. Maintain deep twilight colors; joyful harvest magic.

**stadt-alltag-winter.png**

> Change summer into a snowy Alpine winter in clear powder blue late afternoon light. Thick soft snow covering roofs, lawns, piled lightly on bare branches, cleared ochre walking paths, a decorated small Christmas fir by the library, red berries and garlands, glowing amber windows. River flowing open blue water with snowy banks.

**stadt-magie-winter.png**

> Change spring into a magical snowy midwinter night. Thick soft snow on roofs and all ground, icicles and frosted leafless branches, cleared walking paths. Enchanted, luminous cyan ice crystals and amber star lanterns. Warm golden window light on blue snow, cozy. River flowing dark turquoise, little patches of ice at the edges.

## Konkurrenz

[Die vier Porträts](../game/assets/konkurrenz.png) sind in zwei Reihen angeordnet. Oben stehen Frank und Isabel, unten Brina und Silvan. [RivalView](../game/scripts/rival_view.gd) verwendet dieselben Ausschnitte am Markt, im Laden und bei einer Bitte um Holz. Die Preise und Antworten werden aus den Spielregeln erzeugt.

> Use case: illustration-story. One perfectly square 2 by 2 tile expression portrait sheet for a cozy original Japanese anime game. Exactly FOUR distinct adult owner-carpenters each in their own square portrait at their workshop. Two equal columns, two equal rows; no gaps, lines or borders between square tiles. No text or lettering or logos anywhere. Japanese hand-painted isekai anime game portrait art, expressive eyes, painterly storybook textures, elegant linework, soft cel shading and bright rim light. Head and shoulders close up facing the viewer as if talking to a colleague, professional warm and confident expressions. Center each face precisely with space for hair. TOP ROW in a real contemporary Bavarian town, sunny daylight, soft-focus woodworkers' tools and furniture behind them. TOP LEFT a broad-shouldered gregarious man aged 55, grey peppered beard and hair, wearing blue work waistcoat, check shirt and pencil over ear. TOP RIGHT stylish woman aged 40, chestnut hair tied in an updo, ruby brooch and dark green blazer. BOTTOM ROW in an artisan workshop of an enchanted fantasy town at blue hour, glowing hanging lanterns, indigo and golden light and woodwork behind them. BOTTOM LEFT a stout adult dwarf woman around 40 years old, ruddy freckled cheeks, thick rust red braid, leather apron and brass earrings, open friendly grin. BOTTOM RIGHT slim refined male elf lord aged 45 with long snow-white hair, long pointed ears, dark violet brocade tunic with gold collar pin and proud thoughtful smile.
