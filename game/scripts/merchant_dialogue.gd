class_name MerchantDialogue
extends RefCounted
## Read-only observations of the current world; conversations consume no day.

static func lines(state: GameState, world_id: String, merchant: String) -> Array[String]:
	var world: Dictionary = state.data.worlds[world_id]
	var offered := ChaosRules.offer_risk(state, world_id)
	var risk := maxi(offered, world.chaos)
	var result: Array[String] = []
	if risk > 70:
		result.append("Die Stadtwache erkundigt sich nach deinen Waren. Viele Käufer trauen sich kaum noch zu dir." if world_id == "fantasy" else "Die Behörden interessieren sich für deine Waren. Viele Käufer trauen sich kaum noch zu dir.")
	elif risk > ChaosRules.ATTENTION_MAX:
		result.append("Über deinen Laden wird viel geredet. Die Neugier schlägt in Misstrauen um; manche Kunden bleiben lieber fern.")
	elif offered >= ChaosRules.ATTENTION_MIN:
		result.append("Deine ungewöhnlichen Waren machen neugierig. Es gibt zusätzliche Interessenten, ohne dass die Leute deswegen beunruhigt sind.")
	elif world.chaos >= ChaosRules.ATTENTION_MIN:
		result.append("Die Leute erinnern sich noch an deinen Laden. Deine jetzige Auslage lockt aber kaum zusätzliche Neugierige an.")
	else:
		result.append("Im Viertel ist es ruhig. Deine Auslage sorgt gerade für wenig Aufsehen.")
	if world.chaos > offered and world.recovery_days > 0:
		result.append("Seit deine Auslage weniger Aufsehen erregt, legt sich die Unruhe allmählich. Das braucht Zeit.")
	for key in ChaosRules.active_variants(state, world_id):
		if world.familiarity.get(key, {}).get("reduction", 0) > 0:
			var prototype := ChaosRules.prototype_from_key(key)
			result.append("An deine Ware „%s“ haben sich die Leute schon etwas gewöhnt. Sie fällt weniger auf als früher." % GameCatalog.name_for(prototype.recipe_id))
			break
	var warnings := 0
	for id in GameCatalog.materials_for(world_id, merchant):
		warnings = maxi(warnings, world.dumping_materials.get(id, 0))
	if warnings > 1:
		result.append("Wegen deiner Billigangebote verlange ich für die betroffenen Rohstoffe inzwischen höhere Preise.")
	elif warnings == 1:
		result.append("Deine Billigangebote verärgern uns Händler. Machst du so weiter, werden die benötigten Rohstoffe für dich teurer.")
	elif world.reputation < ReputationRules.INITIAL_REPUTATION:
		result.append("Andere Händler sind wegen deiner Billigangebote noch verärgert.")
	return result
