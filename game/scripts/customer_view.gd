class_name CustomerView
extends RefCounted
## Each column is one regular. Their expression changes with the conversation.

const SHEETS := {"real": "res://assets/stammkunden-alltag.png", "fantasy": "res://assets/stammkunden-magie.png"}


static func portrait(world: String, index: int, mood: String) -> AtlasTexture:
	var region := AtlasTexture.new()
	region.atlas = load(SHEETS[world])
	var cell := region.atlas.get_size() / 3.0
	var row: int = {"neutral": 0, "happy": 1, "worried": 2}.get(mood, 0)
	region.region = Rect2(Vector2(index, row) * cell, cell).grow(-3)
	return region


static func _face(parent: Control, world: String, guest: Dictionary, side: int) -> TextureRect:
	var photo := TextureRect.new()
	photo.name = "Portrait_" + guest.id
	photo.texture = portrait(world, guest.index, guest.get("mood", "neutral"))
	photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.custom_minimum_size = Vector2(side, side)
	photo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(photo)
	return photo


static func invite(view: TradeView, parent: Control) -> void:
	var guest := RegularCustomers.visit(view.state, view.world_id, view.location_id)
	if guest.is_empty():
		return
	if parent is WorkshopView:
		var visitor := ShopVisitor.new(view.world_id, guest)
		parent.add_child(visitor)
		visitor.pressed.connect(view._change_tab.bind("Stammgäste"))
	var link := UiHelpers.small_button(parent, guest.name + "   ›", "GreetRegular", view._change_tab.bind("Stammgäste"))
	link.icon = portrait(view.world_id, guest.index, guest.mood)
	link.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	link.add_theme_constant_override("icon_max_width", 48)
	link.add_theme_constant_override("h_separation", 12)
	link.add_theme_font_size_override("font_size", 19)
	link.tooltip_text = guest.title
	link.position = Vector2(12, 12)
	link.modulate.a = 0.7
	var entrance := link.create_tween().set_parallel()
	entrance.tween_property(link, "modulate:a", 1.0, 0.25)
	entrance.tween_property(link, "position:x", 12.0, 0.32).from(0.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


static func show_guests(view: TradeView) -> void:
	var world := view.world_id
	var guest := RegularCustomers.visit(view.state, world, view.location_id)
	var local: Dictionary = view.state.data.worlds[world].regulars
	if not guest.is_empty():
		var card := view._card(guest.title)
		var line := view._row(card)
		var face := _face(line, world, guest, 186)
		face.modulate.a = 0.8
		face.create_tween().tween_property(face, "modulate:a", 1.0, 0.27)
		var words := UiHelpers.column(line, 9)
		words.alignment = BoxContainer.ALIGNMENT_CENTER
		UiHelpers.label(words, "%s  ·  %s" % [guest.name, guest.role], 24)
		RestorationView.revisit(view, words, guest.id)
		UiHelpers.label(words, "%s   /   Kapitel %d von 3" % [guest.bond, guest.chapter], 17, true)
		UiHelpers.label(words, guest.story, 21)
		if guest.status == "offer":
			_offer(view, card, guest)
		elif guest.status == "active":
			_delivery(view, card, guest)
		elif guest.status == "delivered":
			var thanks := view._row(card)
			thanks.add_child(ShopEffect.new())
			var paid := UiHelpers.label(thanks, "Geliefert   ·   " + UiHelpers.money(guest.amount, world == "fantasy"), 21)
			paid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			paid.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	else:
		UiHelpers.label(view._body, "Heute ist niemand zu Besuch. Am dritten und siebten Tag jeder Woche kannst du im Laden oder am gemieteten Marktstand Stammgäste treffen.", 20, true)
	UiHelpers.label(view._body, "Deine Stammgäste", 23)
	var cards := view._row(view._body)
	for index in 3:
		var profile := RegularCustomers.profile(world, index)
		var column := UiHelpers.column(cards, 5)
		var row := view._row(column)
		if local.trust[index] >= 3:
			profile.mood = "happy"
		_face(row, world, profile, 64)
		var info := UiHelpers.column(row, 2)
		UiHelpers.label(info, profile.name, 20)
		UiHelpers.label(info, RegularCustomers.bond_label(local.trust[index]), 16, true)
		UiHelpers.label(column, "%s  ·  %d/3" % [profile.role, local.chapters[index]], 16, true)


static func _offer(view: TradeView, card: Control, guest: Dictionary) -> void:
	var magic := view.world_id == "fantasy"
	UiHelpers.label(card, "%s   ·   Lieferung bis einschließlich Tag %d" % [GameCatalog.name_for(guest.recipe_id), guest.due], 20)
	UiHelpers.label(card, "Für das gewünschte Holz gibt es einen Aufpreis und doppelt so viel Vertrauen.", 18, true)
	var choices := view._row(card)
	for option in ["accept", "personal", "decline"]:
		var caption := "Ablehnen"
		if option == "accept":
			caption = "Holz frei wählbar · " + UiHelpers.money(guest.amount, magic)
		elif option == "personal":
			caption = GameCatalog.name_for(guest.material_id) + " · " + UiHelpers.money(guest.personal_amount, magic)
		var button := UiHelpers.small_button(choices, caption, "Regular_" + option, view.command_requested.emit.bind("answer_regular", [option]), option != "personal")
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL if option != "decline" else Control.SIZE_FILL
		button.custom_minimum_size.y = 46


static func _delivery(view: TradeView, card: Control, guest: Dictionary) -> void:
	var item := GameCatalog.name_for(guest.recipe_id)
	if guest.personal:
		item += " aus " + GameCatalog.name_for(guest.material_id)
	UiHelpers.label(card, "%s   ·   %s   ·   bis Tag %d" % [item, UiHelpers.money(guest.amount, view.world_id == "fantasy"), guest.due], 20)
	var matches := RegularCustomers.candidates(view.state, view.world_id)
	if not matches.is_empty():
		var labels := []
		for id in matches:
			labels.append(view._piece_name(id))
		var selector := view._select(card, "RegularPiece", matches, labels)
		UiHelpers.small_button(card, "Aus dem Lager liefern", "DeliverRegular", func() -> void:
			view.command_requested.emit("deliver_regular", [selector.get_selected_metadata()]), false)
	else:
		UiHelpers.label(card, "Im Lager fehlt das passende Möbelstück. Du kannst es im Laden bauen oder aus der Auslage nehmen.", 18, true)
		if view.location_id == "shop":
			UiHelpers.small_button(card, "Zur Herstellung", "CraftForRegular", func() -> void:
				view.memory.CraftRecipe = guest.recipe_id
				if guest.personal:
					view.memory.Material_wood = guest.material_id
				view._change_tab("Herstellen"))
