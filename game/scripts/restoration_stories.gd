class_name RestorationStories
extends RefCounted
## Indices in materials and responses are the saved repair choices. Keep the
## two routes in the same order so an old repair always tells the same story.

const JOBS := {
	"oskar": {
		"name": "Oskar", "title": "Ein Strich für Lotta", "world": "real",
		"recipe": "desk", "materials": ["beech", "moonwood"],
		"request": "Die Kante an meinem Schreibtisch ist gespalten. Lotta misst dort jeden Samstag, ob ihre Hand schon so weit reicht wie meine damals.",
		"clue": "Neben zwei kleinen Handabdrücken stehen Jahreszahlen. Eine Schiene aus Buche lässt die Kerben frei. Eine neue Leiste aus Mondholz bietet Platz für Lottas eigene Reihe.",
		"notes": [
			"Die Schiene aus Buche passt gerade zwischen zwei Reihen kleiner Kerben. Oskar spreizt die Finger über der längsten.\n\n„Das war das Jahr, in dem ich zum ersten Mal meine ganze Hand um Großvaters Taschenuhr legen konnte.“",
			"Die Leiste aus Mondholz sitzt. Auf der glatten Fläche spiegelt sich der Bleistift, den Oskar aus der Westentasche zieht.\n\n„Jetzt darf Lotta die erste Kerbe machen. Die Späne mit meinen alten Strichen nehme ich mit, wenn du erlaubst.“"
		],
		"responses": [
			"Seit Samstag reicht Lottas kleiner Finger bis an meinen Strich. Jetzt darf sie die große Zange aus der Schublade nehmen.",
			"An der neuen Leiste leuchtet Lottas erster Strich bis in die Nacht. Den alten mit meinem Namen hätte ich ihr gern noch gezeigt."
		]
	},
	"tarek": {
		"name": "Tarek", "title": "Auf den vierten Schlag", "world": "real",
		"recipe": "padded_chair", "materials": ["linen", "fairy_silk"],
		"request": "Der alte Polsterstuhl im Café hat einen Riss. Wenn mein Vater darauf wippte, wussten alle Musiker, wann sie einsetzen mussten.",
		"clue": "Das Leinen knarrt an der Naht. Im gleichen Gewebe hält der alte Stich. Ein Bezug aus Feenseide würde beim Wippen leise mitsingen.",
		"notes": [
			"Tarek drückt den Daumen in die Leinennaht. Das vertraute Knarren kommt einen Schlag zu früh. Er probiert es noch einmal.\n\n„Ach, natürlich. Vater hat immer erst mit dem linken Fuß gewippt!“",
			"Als Tarek sich auf den Stuhl setzt, zittert ein hoher Ton durch die Feenseide. Er räuspert sich und trifft beim zweiten Versuch den Ton.\n\n„Und ich dachte, wir hätten keinen Platz mehr für ein Instrument.“"
		],
		"responses": [
			"Gestern hat der Stuhl genau auf den vierten Schlag geknarrt. Ich hätte schwören können, mein Vater sitzt am Fenster.",
			"Jetzt summt der Stuhl beim Wippen. Die Gitarristin hat ihm ein kleines Solo geschrieben. Freitag führen wir es auf!"
		]
	},
	"borin": {
		"name": "Borin", "title": "Großvaters Werkzeugtruhe", "world": "fantasy",
		"recipe": "wooden_chest", "materials": ["fantasy_iron_nails", "stainless_nails"],
		"request": "Großvaters Truhe hat uns drei Generationen lang den Feierabend angesagt. Jetzt hängt der Riegel bloß noch an einem Nagel.",
		"clue": "Ein eingeschlagener Hammer kennzeichnet das alte Eisen. Die Köpfe der Eisennägel lassen dem Riegel Spiel. Die breiten Edelstahlköpfe halten ihn fest am Holz.",
		"notes": [
			"Die neuen Eisennägel tragen jetzt dasselbe Hammerzeichen wie die alten. Borin hat darauf bestanden, es selbst einzuschlagen. Yuna schreibt seine Worte dazu.\n\n„Ein Hammer für ihn, einer für mich. Vom Klang her kann ich unsere beiden Schläge schon nicht mehr unterscheiden.“",
			"Auf den blanken Köpfen aus Edelstahl siehst du zwei kleine Borins. Beide runzeln die Stirn. Yuna schreibt dir auf, was er sagt.\n\n„So fest hat der Riegel noch nie gesessen. Darf ich den losen Nagel behalten? Auf dem steht noch Großvaters Zeichen.“"
		],
		"responses": [
			"Klack! Beim ersten Zuschlagen legte die ganze Schmiede den Hammer weg. Es war erst Mittag. Wir haben trotzdem zugemacht.",
			"Kein Rost, kein Wackeln. Nur hört jetzt keiner mehr, wann Feierabend ist. Ich rufe selbst. Die Lehrlinge meinen, der alte Riegel klang freundlicher."
		]
	},
	"nela": {
		"name": "Nela", "title": "Der tragbare Kartentisch", "world": "fantasy",
		"recipe": "side_table", "materials": ["ironwood", "pine"],
		"request": "Mein Kartentisch ist beim Abstieg in die Schlucht gestürzt. Den letzten Weg ins Tal möchte ich oben am Pass einzeichnen.",
		"clue": "Unter der gebrochenen Platte sitzt ein Tragegurt. Eisenholz steht selbst im Sturm fest. Eine Platte aus Kiefer wiegt auf dem langen Aufstieg viel weniger.",
		"notes": [
			"Die Platte aus Eisenholz bleibt liegen, als Nela gegen das Tischbein tritt. An der Kante befestigt sie eine kleine Messingklammer.\n\n„Damit der Wind höchstens noch mich mitnimmt.“",
			"Nela hebt den Kartentisch mit einer Hand an. Ihre Finger bleiben an einem runden Astloch in der Kiefer hängen.\n\n„Von hier aus sieht das aus wie ein See. Ich weiß schon, wo ich auf der Karte mein Lager aufschlage.“"
		],
		"responses": [
			"Am Pass hat mir der Wind die Mütze vom Kopf gerissen. Der Tisch stand wie ein Fels. Beim nächsten Mal leihst du mir aber deinen Rücken!",
			"Mit der leichten Platte bin ich noch vor Sonnenaufgang oben angekommen. Den Schattenweg sieht man nur bei diesem Licht. Hier, schau auf die Karte!"
		]
	},
	"door": {
		"name": "Lumi", "title": "Die kleine Tür", "world": "fantasy",
		"recipe": "door", "materials": ["oak", "moonwood"],
		"request": "Klopf dreimal von unten gegen die Theke. Hörst du, wo es hohl klingt? Genau dort hast du damals eine winzige Tür ins Holz geritzt.",
		"clue": "Hinter dem losen Brett steckt eine viel ältere Holztür. Der untere Rand ist weggebrochen. Auf der Eiche erkennst du Omas Zeichen. In der Fuge schimmert Mondstaub.",
		"responses": [
			"Da ist es wieder, das leise Klopfen. Leg dein Ohr an die Eiche. So hat deine Oma mich zum ersten Mal gehört.",
			"Durch das Mondholz sehe ich deine Finger leuchten. Damals war der Spalt so schmal, dass nur ein einziger Lichtstrahl hindurchpasste."
		]
	}
}


static func available(state: GameState, id: String) -> bool:
	return id in JOBS and (id != "door" or state.data.journal.pages.has("first_visitor"))


static func note(state: GameState, id: String) -> String:
	var route: int = state.data.restoration.jobs[id].route
	if id != "door":
		return JOBS[id].notes[route]
	var opening := "Du hast die kleine Tür wiedergefunden. Unter deiner Zeichnung lag das Original."
	for turn in state.data.spirits.lumi.log:
		if turn.choice == "remember":
			opening = "Dreimal klopfen. Jetzt weißt du wieder, wie es geht. Weißt du auch, wer damit angefangen hat?"
	var memory := "Am Abend meiner Gesellenprüfung klopfte es dreimal im Lager. Ich kniete mich auf die Dielen und zog die lose Fußleiste ab. Dahinter saß eine winzige Eichentür. Durch den Spalt schlüpfte Lumi."
	memory += "\n\nAn Lumis Brust glänzte dieselbe Schwalbe wie an meiner Haarspange. Als ich aufblickte, war die ganze Wand eine türkisfarbene Tür. Ich zog an den goldenen Griffen und trat ins Freie. Drüben roch es nach nassem Farn. Als ich zurückkam, klebten mir silberne Blätter an den Schuhen."
	var ending := [
		"Die kleine Tür nahm ich später mit in den neuen Laden. Leg dein Ohr an die Eiche. Vielleicht klopft es heute für dich.",
		"Am Morgen lag Mondstaub auf der Schwelle. Seither wollte ich dem Türchen ein Stück Mondholz einsetzen. Du bist mir zuvorgekommen."
	]
	return opening + "\n\n" + memory + "\n\n" + ending[route]


static func farewell(state: GameState) -> String:
	if state.data.restoration.jobs.door.route == 0:
		return "Dreimal klopfst du auf die kleine Eichentür. Ein vierter Schlag antwortet. Lumi kennt dich inzwischen gut genug, um dich zu necken."
	return "Im Mondholz der kleinen Tür schimmert ein silbernes Farnblatt. Du legst es zwischen die letzten beiden Seiten, genau dort, wo Omas Name steht."
