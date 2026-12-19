class_name MerchantDialogue
extends RefCounted
## Read-only observations of the current world; conversations consume no day.

enum Mood { FRIENDLY, GUARDED, COLD }
const COLD_AFTER_DUMPING_DAYS := 3

# Greetings and replies follow the order of Mood. The street observations
# reflect the shop window, independently of the supplier's personal opinion.
const PROFILES := {
	"real": {
		"smith": {
			"name": "Hannes",
			"greetings": [
				"Komm rein! Ich leg den Hammer kurz weg.",
				"Na, wie knapp kalkulierst du heute?",
				"Für deine Schleuderpreise leg ich den Hammer kaum noch weg."
			],
			"topic": "Reicht Eisen?",
			"replies": [
				"Für einen Küchenstuhl? Klar. Deine Oma hat die Eisennägel gleich schachtelweise mitgenommen.",
				"Eisen hält. Rechne beim Verkauf auch das Holz mit ein.",
				"Ja. Und meine Nägel haben ihren Preis, genau wie deine Arbeit."
			],
			"quiet": "Wenn der Hammer ruht, hört man die Spatzen. Um deinen Laden ist es ruhig.",
			"curious": "Vorhin wollte jemand wissen, wie du deine Möbel zusammenhältst.",
			"uneasy": "Sogar die Leute in meiner Werkstatt tuscheln über deine Auslage."
		},
		"sawmill": {
			"name": "Jule",
			"greetings": [
				"Grüß dich! Riechst du die frische Kiefer?",
				"Was brauchst du? Über deine Preise reden wir noch.",
				"Bei deinen Preisen vergeht mir die Lust am Plaudern."
			],
			"topic": "Wohin mit Restholz?",
			"replies": [
				"Bring mir meine unverbauten Posten zurück. Ich zahl dir den halben Basispreis, auch wenn die Woche teuer war.",
				"Mein Holz nehm ich lose zurück. Zum halben Basispreis.",
				"Nur mein eigenes, unverarbeitet. Halber Basispreis. Das war’s."
			],
			"quiet": "Vom Holzstapel aus seh ich die ganze Straße. Bei dir ist alles ruhig.",
			"curious": "Die Leute vom Sägewerk wollen nach Feierabend dein Schaufenster sehen.",
			"uneasy": "Die Fahrer reden beim Abladen über die seltsamen Dinge in deinem Fenster."
		},
		"tailor": {
			"name": "Greta",
			"greetings": [
				"Grüß dich, mein Kind. Setz dich, ich fädel nur schnell ein.",
				"Weißt du noch, was gute Handarbeit wert ist?",
				"Zum Plaudern ist mir heute jeder Stich zu schade."
			],
			"topic": "Wofür ist Samt?",
			"replies": [
				"Für einen Polsterstuhl! Das Rezept gibt’s in der Bibliothek. Und streich mal mit der Hand über diesen Flor.",
				"Für Polsterstühle. Das Rezept bekommst du in der Bibliothek.",
				"Für Polsterstühle. Wer Samt verramscht, sollte lieber beim Holz bleiben."
			],
			"quiet": "Bei der Anprobe ging es nur um Säume und Ärmel. Dein Laden sorgt kaum für Aufsehen.",
			"curious": "Die Kundschaft dreht sich bei der Anprobe dauernd nach deinem Fenster um.",
			"uneasy": "Beim Abstecken hat mich eine Kundin vor deiner Auslage gewarnt."
		}
	},
	"fantasy": {
		"smith": {
			"name": "Rava",
			"greetings": [
				"Nur herein! Die Funken beißen heute kaum.",
				"Deine Preise sorgen für dicke Luft an der Esse.",
				"Fass dich kurz. Deine Billigangebote machen mir genug Ärger."
			],
			"topic": "Was summt da?",
			"replies": [
				"Die magischen Nägel! Wenn ich den Deckel hebe, stimmen sie sich auf meinen Hammer ein.",
				"Die magischen Nägel. So viel Arbeit hörst du in keinem gewöhnlichen Nagel.",
				"Meine magischen Nägel. Sogar sie brummen über deine Preise."
			],
			"quiet": "Nur die Esse zischt. Um deinen Laden ist es still.",
			"curious": "Ein Geselle hat vor lauter Staunen über dein Fenster fast die Glut vergessen.",
			"uneasy": "An der Esse munkelt man, bei dir gehe es nicht mit rechten Dingen zu."
		},
		"sawmill": {
			"name": "Elian",
			"greetings": [
				"Willkommen. Komm ans Licht, hier siehst du die Maserung.",
				"Holz wächst langsam. Deine Preise fallen schnell.",
				"Such dein Holz aus. Über seinen Wert streite ich nicht mehr."
			],
			"topic": "Leuchtet Mondholz?",
			"replies": [
				"Halte es schräg ins Licht. Siehst du den Schimmer? Als hätte der Baum den Mond im Holz bewahrt.",
				"Es schimmert im Licht. So eine Maserung hat ihren Preis.",
				"Es schimmert. Die Geschichte dazu spare ich mir bei deinen Preisen."
			],
			"quiet": "Von der Mühle bis zu deiner Tür liegt die Gasse still da.",
			"curious": "Selbst die schweigsamen Flößer fragen nach den Waren in deinem Fenster.",
			"uneasy": "Die Flößer trauen den Dingen in deinem Fenster nicht."
		},
		"tailor": {
			"name": "Lyra",
			"greetings": [
				"Willkommen! Pass auf, die Feenseide kitzelt.",
				"Selbst im Nähkreis spricht man schon über deine Preise.",
				"Die Schere ist scharf. Meine Geduld ist am Ende."
			],
			"topic": "Hält Feenseide?",
			"replies": [
				"Meine Hängematte ist aus Feenseide. Ich schlafe über dem Mühlbach. Das sagt dir wohl genug!",
				"Sie trägt mich bequem. Ob dein Preis die Kosten trägt, ist eine andere Frage.",
				"Sie hält mehr aus als der gute Wille der Händler."
			],
			"quiet": "Mein Nähkreis hat sich heute nur über Stoffe unterhalten. Um deinen Laden ist es ruhig.",
			"curious": "Im Nähkreis raten wir, woher du diese seltsamen Waren hast.",
			"uneasy": "Im Nähkreis geht das Gerücht um, deine Waren seien verhext."
		}
	}
}


static func name_for(world: String, merchant: String) -> String:
	return PROFILES[world][merchant].name


static func _warnings(world: Dictionary, world_id: String, merchant: String) -> int:
	var count := 0
	for id in GameCatalog.materials_for(world_id, merchant):
		count = maxi(count, world.dumping_materials.get(id, 0))
	return count


static func mood_for(state: GameState, world: String, merchant: String) -> Mood:
	var local: Dictionary = state.data.worlds[world]
	var lost_reputation: int = ReputationRules.INITIAL_REPUTATION - local.reputation
	var warnings := _warnings(local, world, merchant)
	if lost_reputation >= COLD_AFTER_DUMPING_DAYS or ReputationRules.surcharge(warnings) > 0:
		return Mood.COLD
	if lost_reputation > 0 or warnings > 0:
		return Mood.GUARDED
	return Mood.FRIENDLY


static func greeting(state: GameState, world: String, merchant: String) -> String:
	return PROFILES[world][merchant].greetings[mood_for(state, world, merchant)]


static func topic(world: String, merchant: String) -> String:
	return PROFILES[world][merchant].topic


static func reply(state: GameState, world: String, merchant: String) -> String:
	return PROFILES[world][merchant].replies[mood_for(state, world, merchant)]


static func lines(state: GameState, world_id: String, merchant: String) -> Array[String]:
	var world: Dictionary = state.data.worlds[world_id]
	var speaker: Dictionary = PROFILES[world_id][merchant]
	var offered := ChaosRules.offer_risk(state, world_id)
	var risk := maxi(offered, world.chaos)
	var result: Array[String] = []
	if risk > 70:
		result.append("Die Stadtwache erkundigt sich nach deinen Waren. Viele Käufer trauen sich kaum noch zu dir." if world_id == "fantasy" else "Die Behörden interessieren sich für deine Waren. Viele Käufer trauen sich kaum noch zu dir.")
	elif risk > ChaosRules.ATTENTION_MAX:
		result.append(speaker.uneasy + " Das Misstrauen hält manche Kunden fern.")
	elif offered >= ChaosRules.ATTENTION_MIN:
		result.append(speaker.curious + " Deine ungewöhnlichen Waren locken zusätzliche Interessenten an.")
	elif world.chaos >= ChaosRules.ATTENTION_MIN:
		result.append("Die Leute erinnern sich noch an deinen Laden. Deine jetzige Auslage lockt aber kaum zusätzliche Neugierige an.")
	else:
		result.append(speaker.quiet)
	if world.chaos > offered and world.recovery_days > 0:
		result.append("Seit deine Auslage weniger Aufsehen erregt, legt sich die Unruhe allmählich. Das braucht Zeit.")
	for key in ChaosRules.active_variants(state, world_id):
		if world.familiarity.get(key, {}).get("reduction", 0) > 0:
			var prototype := ChaosRules.prototype_from_key(key)
			result.append("An deine Ware „%s“ haben sich die Leute schon etwas gewöhnt. Sie fällt weniger auf als früher." % GameCatalog.name_for(prototype.recipe_id))
			break
	var warnings := _warnings(world, world_id, merchant)
	if warnings > 1:
		result.append("Wegen deiner Billigangebote verlange ich für die betroffenen Rohstoffe inzwischen höhere Preise.")
	elif warnings == 1:
		result.append("Deine Billigangebote verärgern uns Händler. Machst du so weiter, werden die benötigten Rohstoffe für dich teurer.")
	elif world.reputation < ReputationRules.INITIAL_REPUTATION:
		result.append("Andere Händler sind wegen deiner Billigangebote noch verärgert.")
	return result
