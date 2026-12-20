class_name ChanceView
extends RefCounted
## Show costs and resulting relationships before a binding decision.

static func show_encounter(view: TradeView) -> void:
	var scene := ChanceRules.encounter(view.state, view.world_id)
	if scene.is_empty():
		return
	var card := view._card(scene.title)
	card.name = "ChanceCard"
	var row := view._row(card)
	RivalView.portrait(row, view.world_id, scene.index, 104)
	var words := UiHelpers.column(row, 5)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	UiHelpers.label(words, scene.name + "  ·  " + RivalRules.STORES[scene.index], 20)
	if not scene.choice.is_empty():
		UiHelpers.label(words, "„%s“" % scene.reply, 19).name = "ChanceReply"
		return
	UiHelpers.label(words, "„%s“" % scene.story, 19).name = "ChanceStory"
	for option in scene.options:
		var line := view._row(card)
		var action := UiHelpers.small_button(line, option.label, "ChanceChoice_" + option.choice,
			view.command_requested.emit.bind("answer_chance", [option.choice]), true)
		action.custom_minimum_size.x = 205
		action.disabled = not option.enabled
		var detail := UiHelpers.label(line, option.detail, 17)
		detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		detail.name = "ChanceDetail_" + option.choice
	UiHelpers.label(card, "Du kannst die Frage heute offenlassen. Es wird nichts abgegeben oder gekauft.", 17, true)
