class_name SpiritView
extends RefCounted
## The day plan is visible even before the first lesson or on a quiet day.

const BONDS := ["Unbekannt", "Bekannt", "Vertraut", "Befreundet"]


static func portrait(parent: Control, id: String, extent: Vector2) -> TextureRect:
	var photo := TextureRect.new()
	photo.name = "SpiritPortrait_" + id
	photo.texture = load("res://assets/guest-%s.png" % id)
	photo.custom_minimum_size = extent
	photo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	parent.add_child(photo)
	return photo


static func _relation(state: GameState, id: String) -> String:
	var bond := SpiritGuests.bond(state, id)
	if bond == 0 and not state.data.spirits[id].log.is_empty():
		return "Distanziert"
	return BONDS[bond]


static func _conversation(view: TradeView, guest: Dictionary) -> void:
	var memory: bool = guest.status == "memory" or guest.choice in SpiritGuests.SECRET
	var card := view._card("Der erste Besucher" if memory else "Heute in der Werkstatt")
	card.name = "SpiritCard"
	var row := view._row(card)
	portrait(row, guest.id, Vector2(158, 232))
	var words := UiHelpers.column(row, 9)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	var who := "%s  ·  %s" % [guest.name, guest.role]
	if guest.status != "fragment":
		who += "  ·  " + _relation(view.state, guest.id)
	UiHelpers.label(words, who, 18, true)
	if guest.status != "fragment":
		RestorationView.revisit(view, words, "door" if guest.id == "lumi" else guest.id)
	if memory:
		UiHelpers.label(words, "Im Abendlicht glüht die Messingschwalbe blau auf. Lumi schlüpft unter ihrem Flügel hervor.", 18, true)
	UiHelpers.label(words, "„%s“" % guest.story, 20).name = "SpiritText"
	if guest.status == "fragment":
		UiHelpers.label(words, "Du verstehst nur einzelne Laute. In der Fantasybibliothek kannst du Kommunikation lernen.", 18, true)
	elif guest.status == "memory":
		UiHelpers.label(words, "Du hast keine Erinnerung an diesen Besuch. Warum hat Oma dir nie davon erzählt?", 18, true)
	elif guest.choice in SpiritGuests.SECRET:
		UiHelpers.label(words, "Ein gefaltetes Blatt löst sich aus dem Holz. Heute Abend legst du es in Omas Werkstattbuch.", 18, true)
	for choice in guest.choices:
		var button := UiHelpers.small_button(words, guest.choices[choice], "SpiritChoice_" + choice,
			view.command_requested.emit.bind("answer_spirit", [choice]))
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not guest.choices.is_empty():
		var next := SpiritGuests.next_day(view.state.data.worlds.fantasy.day + 1, guest.id)
		var hint := "Du kannst auch beim nächsten Besuch an Tag %d antworten." % next
		if not view.state.data.inheritance.is_empty() and next >= InheritanceRules.DUE_DAY:
			hint = "Heute ist der letzte Besuch vor der Abrechnung. Eine Antwort ist freiwillig."
		UiHelpers.label(card, hint, 16, true)


static func _plan(view: TradeView, day: int) -> void:
	var card := view._card("Nächste Besuche")
	var row := view._row(card)
	var date := day
	for index in SpiritGuests.IDS.size():
		date = SpiritGuests.next_day(date)
		var id := SpiritGuests.visitor(date)
		var person := SpiritGuests.profile(id)
		var column := UiHelpers.column(row, 2)
		var photo := portrait(column, id, Vector2(70, 94))
		photo.tooltip_text = person.role
		UiHelpers.label(column, person.name, 19).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if view.state.data.skills.communication == 1:
			UiHelpers.label(column, _relation(view.state, id), 16, true).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var when := "Tag %d" % date
		if not view.state.data.inheritance.is_empty() and date >= InheritanceRules.DUE_DAY:
			when = "Kein Termin"
		UiHelpers.label(column, when, 17).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		date += 1


static func show_guests(view: TradeView) -> void:
	var guest := SpiritGuests.visit(view.state, view.world_id)
	if guest.is_empty():
		var hint := "Heute ist es ruhig. Am zweiten und fünften Tag jeder Woche kommt Besuch in den Fantasyladen."
		if view.state.data.skills.communication == 0:
			hint += " Lerne in der Fantasybibliothek Kommunikation, um mit den vier Gästen zu sprechen."
		UiHelpers.label(view._body, hint, 18, true)
	else:
		_conversation(view, guest)
	CustomOrdersView.show_orders(view)
	_plan(view, view.state.data.worlds.fantasy.day + 1)
