class_name TradeView
extends VBoxContainer
## Presentation only. All mutations are requested through GameSession commands.

signal command_requested(action: String, arguments: Array)
signal refresh_requested
signal journal_requested(piece_id: String)
signal magic_requested(piece_id: String)

var state: GameState
var world_id := ""
var location_id := ""
var learned_today := false
var notice := ""
var memory: Dictionary = {}
var navigation: VBoxContainer
var _scroll: ScrollContainer
var _body: VBoxContainer

func _ready() -> void:
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 10)
	if navigation == null:
		navigation = self
	var subtitle := "Unsere Welt · Handwerk & Alltag" if world_id == "real" else "Fantasywelt · Magie & Möglichkeiten"
	if location_id in ["shop", "weekly"]:
		subtitle = UiHelpers.WORLD_NAMES[world_id]
	var local: Dictionary = state.data.worlds[world_id]
	var date := "Tag %d" % local.day
	UiHelpers.label(navigation, subtitle + ("  ·  " if location_id in ["shop", "weekly"] else "\n") + date, 18, true)
	if location_id in ["shop", "weekly"]:
		var sections := ["Herstellen", "Werkbank", "Lager", "Auslage", "Markt"] if location_id == "shop" else ["Marktgasse", "Mein Stand"]
		if location_id == "weekly" or not local.order.is_empty():
			sections.append("Auftrag")
		if location_id == "weekly":
			sections.append("Markt")
			if not RestorationRules.offer(state, world_id).is_empty() or memory.get("tab") == "Trödel":
				sections.insert(1, "Trödel")
		var guest := RegularCustomers.visit(state, world_id, location_id)
		if location_id == "shop" or state.data.weekly.rented:
			sections.append("Stammgäste")
		if location_id == "weekly" and FestivalRules.scheduled(local.day) >= 0:
			sections.insert(1, "Stadtfest")
		if location_id == "shop" and (state.data.journal.pages.has("swallow") or not local.festival.entries.is_empty()):
			sections.append("Andenken")
		var spirit := SpiritGuests.visit(state, world_id)
		if location_id == "shop" and world_id == "fantasy":
			sections.insert(sections.find("Stammgäste") + 1, "Gäste")
		if not memory.get("tab") in sections:
			memory.tab = sections.front()
		var tabs := VBoxContainer.new()
		tabs.add_theme_constant_override("separation", 3 if sections.size() >= 7 else 6)
		navigation.add_child(tabs)
		for tab in sections:
			var caption: String = "Konkurrenz" if tab == "Markt" else tab
			if tab == "Werkbank" and world_id == "fantasy" and RestorationStories.available(state, "door") and not state.data.journal.pages.has("restored_door"):
				caption += " · Lumi"
			if tab == "Andenken" and not JournalRules.lantern_task(state, world_id).is_empty():
				caption += " · Laterne"
			if tab == "Markt":
				var request := RivalRules.decision(state, world_id)
				var chance := ChanceRules.encounter(state, world_id)
				if not chance.is_empty() and chance.choice.is_empty():
					caption += " · Besuch"
				elif not request.is_empty() and request.choice.is_empty():
					caption += " · Bitte"
				elif not RivalRules.promotion(state, world_id).is_empty():
					caption += " · Rabatt"
			if tab == "Auftrag" and not local.order.is_empty():
				caption += " · bis Tag %d" % local.order.due
			if tab == "Auslage":
				var story := JournalRules.encounter(state, world_id)
				if not story.is_empty():
					caption += " · " + story.name
			if tab == "Stammgäste" and not guest.is_empty():
				caption += " · " + (("Tag %d" % guest.due) if guest.status == "active" else guest.name)
			if tab == "Gäste":
				var due := CustomOrders.next_due(state)
				if due == local.day:
					caption += " · heute fällig"
				elif not spirit.is_empty():
					caption += " · " + spirit.name
				elif due > 0:
					caption += " · bis Tag %d" % due
			var button := UiHelpers.button(tabs, caption, _tab_name(tab), _change_tab.bind(tab), memory.tab != tab)
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.add_theme_font_size_override("font_size", 18 if sections.size() > 7 else 20)
			button.custom_minimum_size.y = 48
			if sections.size() >= 4:
				button.custom_minimum_size.y = 31 if sections.size() >= 7 else 36
				for key in ["normal", "hover", "pressed"]:
					var frame := button.get_theme_stylebox(key).duplicate() as StyleBoxFlat
					frame.content_margin_top = 3 if sections.size() >= 7 else 6
					frame.content_margin_bottom = frame.content_margin_top
					button.add_theme_stylebox_override(key, frame)
	if not notice.is_empty():
		var line := _row(self)
		if memory.erase("just_crafted"):
			var effect := ShopEffect.new()
			effect.name = "CraftEffect"
			effect.piece = state.data.prototypes[state.data.inventory.prototype_ids.back()]
			line.add_child(effect)
		var status := UiHelpers.label(line, notice, 18)
		status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		status.name = "TradeNotice"
	_scroll = ScrollContainer.new()
	_scroll.name = "TradeScroll"
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	UiHelpers.keyboard_scroll(_scroll)
	add_child(_scroll)
	_body = UiHelpers.column(_scroll, 12)
	_body.name = "TradeBody"
	if location_id == "shop" and state.data.skills.enchant == 1:
		var meeting := EnchantmentRules.reunion(state, world_id)
		if not meeting.is_empty():
			var guest: Dictionary = EnchantmentRules.JOBS[meeting]
			UiHelpers.small_button(_body, "Wiedersehen   ·   " + guest.title, "OpenReunion", magic_requested.emit.bind(meeting))
		if FernStory.stage(state, world_id) in ["touch", "answer"]:
			UiHelpers.small_button(_body, "Das silberne Farnblatt   ·   Zur Werkbank", "OpenFern", magic_requested.emit.bind("fern"), false)
	var news := TownEvents.today(state, world_id)
	if location_id == "shop" and not news.is_empty():
		var headline := TownEvents.headline(news, world_id)
		if news in TownEvents.SURCHARGE:
			headline += "   ·   " + TownEvents.price_note(news)
		var line := UiHelpers.label(_body, headline, 20)
		line.tooltip_text = TownEvents.description(news, world_id)
	_populate()
	restore_view.call_deferred()

func _populate() -> void:
	match location_id:
		"library": _library()
		"shop":
			match memory.get("tab", "Herstellen"):
				"Herstellen": _crafting()
				"Werkbank": RestorationView.show_bench(self)
				"Andenken": FestivalView.keepsakes(self)
				"Lager": _warehouse()
				"Auslage": _display()
				"Markt": _market()
				"Auftrag": _order()
				"Stammgäste": CustomerView.show_guests(self)
				"Gäste": SpiritView.show_guests(self)
		_: _merchant()

static func _tab_name(tab: String) -> String:
	return "Tab_Guests" if tab == "Gäste" else "Tab_" + tab


func _change_tab(tab: String) -> void:
	memory.tab = tab
	memory.reset_scroll = true
	refresh_requested.emit()

func remember_view() -> void:
	if memory.erase("reset_scroll"):
		memory.scroll = 0
		memory.focus = _tab_name(memory.tab)
		return
	if is_instance_valid(_scroll):
		memory.scroll = _scroll.scroll_vertical
	var focus := get_viewport().gui_get_focus_owner()
	if focus != null and (is_ancestor_of(focus) or navigation.is_ancestor_of(focus)):
		memory.focus = str(focus.get_parent().name) if focus.get_parent() is SpinBox else str(focus.name)

func restore_view() -> void:
	if memory.erase("story_focus") and find_child("StoryCard", true, false) != null:
		memory.erase("after_slot")
		memory.focus = "Tab_Auslage"
		memory.scroll = 0
	if memory.has("after_slot"):
		memory.focus = "WorkshopSlot_%d" % memory.after_slot
		memory.scroll = 0
		memory.erase("after_slot")
	_scroll.scroll_vertical = int(memory.get("scroll", 0))
	var focus_name: String = memory.get("focus", "")
	if focus_name.is_empty():
		return
	var target := find_child(focus_name, true, false) as Control
	if target == null:
		target = navigation.find_child(focus_name, true, false) as Control
	if target is SpinBox:
		target.get_line_edit().grab_focus()
	elif target != null and target.is_visible_in_tree() and not (target is BaseButton and target.disabled):
		target.grab_focus()
	else:
		var tab := navigation.find_child(_tab_name(memory.get("tab", "Herstellen")), true, false) as Button
		if tab != null:
			tab.grab_focus()
		else:
			focus_initial()

func focus_initial() -> void:
	if location_id in ["shop", "weekly"]:
		navigation.find_child(_tab_name(memory.get("tab", "Herstellen")), true, false).grab_focus.call_deferred()
	else:
		UiHelpers.focus_first(self)

func _card(title: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"ItemPanel"
	_body.add_child(panel)
	if world_id == "fantasy":
		var style := panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
		style.bg_color = Color(0.978, 0.962, 0.99)
		style.border_color = Color(0.49, 0.40, 0.65)
		panel.add_theme_stylebox_override("panel", style)
	var body := UiHelpers.column(panel, 8)
	UiHelpers.label(body, title, 24)
	return body

func _row(parent: Node) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)
	return row

func _price_text(amount: int) -> String:
	return "%d,%02d" % [amount / 100, amount % 100]

func _price_input(parent: Node, key: String, initial: String = "") -> LineEdit:
	var edit := LineEdit.new()
	edit.name = key
	var currency := "€" if world_id == "real" else "S"
	edit.placeholder_text = "Preis in " + currency
	edit.custom_minimum_size = Vector2(180, 48)
	edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	edit.max_length = 16
	edit.text = memory.get(key, initial)
	edit.text_changed.connect(func(value: String) -> void: memory[key] = value)
	parent.add_child(edit)
	var unit := UiHelpers.label(parent, currency)
	unit.autowrap_mode = TextServer.AUTOWRAP_OFF
	unit.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return edit

func _offer_price_hint(card: Node, edit: LineEdit, index: int, current_price: int) -> void:
	var hint := UiHelpers.label(card, "", 18)
	hint.name = "OfferPriceHint_%d" % index
	var amount := UiHelpers.money(current_price, world_id == "fantasy")
	var update_hint := func(text: String) -> void:
		var draft := parse_price(text)
		hint.visible = draft != current_price
		if not hint.visible:
			hint.text = ""
		elif draft < 0:
			hint.text = "Ungültige Eingabe. Es gelten weiterhin %s pro Stück." % amount
		else:
			hint.text = "Bis du „Preis setzen“ wählst, gelten %s pro Stück." % amount
	hint.resized.connect(func() -> void:
		if hint.is_visible_in_tree() and edit.has_focus():
			_scroll.ensure_control_visible(hint))
	edit.text_changed.connect(update_hint)
	update_hint.call(edit.text)

static func parse_price(text: String) -> int:
	var expression := RegEx.new()
	expression.compile("^[0-9]+([,.][0-9]{1,2})?$")
	var clean := text.strip_edges()
	if expression.search(clean) == null:
		return -1
	var parts := clean.replace(",", ".").split(".")
	if parts[0].length() > 11:
		return -1
	var amount := int(parts[0]) * 100
	if parts.size() == 2:
		amount += int(parts[1].rpad(2, "0"))
	return amount if amount >= 1 and amount <= GameState.MAX_VALUE else -1

func _select(parent: Node, key: String, choices: Array, labels: Array) -> OptionButton:
	var selector := OptionButton.new()
	selector.name = key
	selector.custom_minimum_size.y = 48
	selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selector.fit_to_longest_item = false
	parent.add_child(selector)
	for index in choices.size():
		selector.add_item(labels[index])
		selector.set_item_metadata(index, choices[index])
		if memory.get(key) == choices[index]:
			selector.select(index)
	if choices.is_empty():
		selector.add_item("Nichts verfügbar")
		selector.disabled = true
	else:
		memory[key] = selector.get_selected_metadata()
	selector.item_selected.connect(func(_index: int) -> void: memory[key] = selector.get_selected_metadata())
	return selector

func _merchant() -> void:
	var news := TownEvents.today(state, world_id)
	if news in TownEvents.SURCHARGE and (news == "snow" or location_id == "sawmill"):
		UiHelpers.label(_body, TownEvents.title(news, world_id) + " · " + TownEvents.price_note(news), 19)
	var conversation := _card(MerchantDialogue.name_for(world_id, location_id))
	var scene := _row(conversation)
	var portrait := MerchantPortrait.new()
	portrait.name = "MerchantPortrait"
	portrait.state = state
	portrait.merchant_id = location_id
	portrait.world_id = world_id
	scene.add_child(portrait)
	var speech := UiHelpers.column(scene, 12)
	speech.alignment = BoxContainer.ALIGNMENT_CENTER
	UiHelpers.label(speech, "„%s“" % MerchantDialogue.greeting(state, world_id, location_id), 21)
	var topics := HFlowContainer.new()
	topics.add_theme_constant_override("h_separation", 10)
	speech.add_child(topics)
	var dialogue := UiHelpers.label(conversation, "\n".join(MerchantDialogue.lines(state, world_id, location_id)), 18, true)
	dialogue.name = "MerchantDialogueText"
	dialogue.visible = memory.get("dialogue_open", false)
	var reply := UiHelpers.label(conversation, MerchantDialogue.reply(state, world_id, location_id), 19)
	reply.name = "MerchantReply"
	reply.visible = memory.get("reply_open", false)
	UiHelpers.small_button(topics, "Über die Lage sprechen", "TalkButton", func() -> void:
		memory.dialogue_open = not dialogue.visible
		dialogue.visible = memory.dialogue_open
		memory.reply_open = false
		reply.hide(), false)
	UiHelpers.small_button(topics, MerchantDialogue.topic(world_id, location_id), "TopicButton", func() -> void:
		memory.reply_open = not reply.visible
		reply.visible = memory.reply_open
		memory.dialogue_open = false
		dialogue.hide())
	for id in GameCatalog.materials_for(world_id, location_id):
		var item := GameCatalog.material(id)
		var price: int = state.data.worlds[world_id].prices[id]
		var stock: int = state.data.inventory.materials.get(id, 0)
		var card := _card(item.name)
		UiHelpers.label(card, item.description, 18, true)
		if ReputationRules.surcharge(state.data.worlds[world_id].dumping_materials.get(id, 0)) > 0:
			UiHelpers.label(card, "„Nach deinen Billigangeboten bekommst du diesen Rohstoff nur noch mit Aufschlag.“", 18, true)
		UiHelpers.label(card, "%s je Posten · Lager: %d · Unbegrenzt lieferbar" % [UiHelpers.money(price, world_id == "fantasy"), stock], 20)
		var row := _row(card)
		var quantity_label := UiHelpers.label(row, "Menge", 18)
		quantity_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		var quantity := SpinBox.new()
		quantity.name = "Quantity_" + id
		quantity.min_value = 1
		quantity.max_value = 1_000_000
		quantity.step = 1
		quantity.update_on_text_changed = true
		quantity.custom_minimum_size = Vector2(150, 48)
		quantity.value = memory.get(quantity.name, 1)
		row.add_child(quantity)
		quantity.value_changed.connect(func(value: float) -> void: memory[quantity.name] = int(value))
		var total := UiHelpers.label(row, UiHelpers.money(price * int(quantity.value), world_id == "fantasy"), 20)
		total.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		quantity.value_changed.connect(func(value: float) -> void: total.text = UiHelpers.money(price * int(value), world_id == "fantasy"))
		UiHelpers.button(row, "Kaufen", "Buy_" + id, func() -> void:
			quantity.apply()
			command_requested.emit("buy_material", [id, int(quantity.value)]))
		if stock > 0:
			var resale_price := GameCatalog.resale_price(id)
			UiHelpers.label(card, "Rückkauf für %s je Posten · 50 %% des Basispreises" % UiHelpers.money(resale_price, world_id == "fantasy"), 18, true)
			var resale_row := _row(card)
			var resale_total := UiHelpers.label(resale_row, "", 20)
			resale_total.name = "ResaleTotal_" + id
			resale_total.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var sell := UiHelpers.button(resale_row, "Verkaufen", "Sell_" + id, func() -> void:
				quantity.apply()
				command_requested.emit("sell_material", [id, int(quantity.value)]), true)
			var update_resale := func(value: float) -> void:
				sell.disabled = int(value) > stock
				if sell.disabled:
					resale_total.text = "Du kannst höchstens %d Posten verkaufen." % stock
					return
				var amount := UiHelpers.money(resale_price * int(value), world_id == "fantasy")
				resale_total.text = "Du erhältst %s für %d Posten." % [amount, int(value)]
			quantity.value_changed.connect(update_resale)
			update_resale.call(quantity.value)
	UiHelpers.label(_body, "Einkäufe gehen ins gemeinsame Lager. Heute bleibt dein eigener Laden geschlossen.", 18, true)

func _library() -> void:
	var learning := _card("Wissen für beide Welten")
	UiHelpers.label(learning, "Tischlern: Stufe %d / 10 · Analyse: %s" % [state.data.skills.carpentry, "bekannt" if state.data.skills.analysis > 0 else "noch unbekannt"], 20)
	UiHelpers.label(learning, "Heute bereits gelernt. Rezeptkäufe sind weiterhin möglich." if learned_today else "Einmal kostenlos lernen – zusätzlich beliebig viele neue Rezepte kaufen.", 18, true)
	var row := _row(learning)
	var carpentry := UiHelpers.button(row, "Tischlern verbessern", "LearnCarpentry", func() -> void: command_requested.emit("learn", ["carpentry"]))
	carpentry.disabled = learned_today or state.data.skills.carpentry >= 10
	if world_id == "fantasy":
		var analysis := UiHelpers.button(row, "Analyse erlernen", "LearnAnalysis", func() -> void: command_requested.emit("learn", ["analysis"]), true)
		analysis.disabled = learned_today or state.data.skills.analysis > 0
		var known_language: bool = state.data.skills.communication > 0
		var speech_row := _row(learning)
		var communication := UiHelpers.button(speech_row, "Kommunikation erlernt" if known_language else "Kommunikation lernen", "LearnCommunication",
			func() -> void: command_requested.emit("learn", ["communication"]), true)
		communication.disabled = learned_today or known_language
		var hint := UiHelpers.label(speech_row, "Verstehe die Gäste aus der anderen Welt und vereinbare Maßanfertigungen.", 17, true)
		hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var bench_row := _row(learning)
		var known: bool = state.data.skills.repair > 0
		var repair := UiHelpers.button(bench_row, "Reparatur erlernt" if known else "Reparatur lernen", "LearnRepair",
			func() -> void: command_requested.emit("learn", ["repair"]), true)
		repair.disabled = learned_today or known
		var note := UiHelpers.label(bench_row, "Untersuche Trödel und rette Erinnerungsstücke an der Werkbank.", 17, true)
		note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var magic_row := _row(learning)
		var magic: bool = state.data.skills.enchant > 0
		var lesson := UiHelpers.button(magic_row, "Verzauberung erlernt" if magic else "Verzauberung lernen", "LearnEnchant",
			command_requested.emit.bind("learn", ["enchant"]), true)
		lesson.disabled = learned_today or magic
		var detail := UiHelpers.label(magic_row, "Verleihe Einzelstücken an der Werkbank Licht, Wärme oder einen Klang.", 17, true)
		detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		detail.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	else:
		UiHelpers.label(learning, "Analyse, Kommunikation, Reparatur und Verzauberung lernst du in der Fantasybibliothek.", 18, true)
	for id in GameCatalog.RECIPES:
		if id == "kitchen_chair":
			continue
		var recipe: Dictionary = GameCatalog.RECIPES[id]
		var card := _card(recipe.name)
		var groups: Array[String] = []
		for group in recipe.groups:
			var amount := GameCatalog.amount(id, group)
			groups.append(("%d × " % amount if amount > 1 else "") + GameCatalog.GROUP_NAMES[group])
		if recipe.has("min_skill"):
			UiHelpers.label(card, "Für den Bau brauchst du Tischlern auf Stufe %d." % recipe.min_skill, 18, true)
		if id == "rocking_chair":
			UiHelpers.label(card, "Material aus beiden Welten erhöht den Wert des Schaukelstuhls.", 18, true)
		UiHelpers.label(card, " + ".join(groups) + " · " + UiHelpers.money(recipe[world_id + "_price"], world_id == "fantasy"), 20)
		var known: bool = id in state.data.recipes
		var buy := UiHelpers.button(card, "In beiden Welten bekannt" if known else "Rezept kaufen", "Recipe_" + id, func() -> void: command_requested.emit("buy_recipe", [id]))
		buy.disabled = known

func _crafting() -> void:
	UiHelpers.label(_body, "Tischlern: Stufe %d · Jeder Bau verbraucht deine gewählten Materialposten." % state.data.skills.carpentry, 20, true)
	var panel := _card("Ein neues Exemplar bauen")
	var line := _row(panel)
	var card := UiHelpers.column(line, 6)
	var ids: Array = state.data.recipes
	var labels: Array = []
	for id in ids:
		labels.append(GameCatalog.name_for(id))
	var recipe_selector := _select(card, "CraftRecipe", ids, labels)
	if ids.is_empty():
		UiHelpers.label(card, "Lerne zuerst ein Rezept in der Bibliothek.", 20)
		return
	recipe_selector.item_selected.connect(func(_index: int) -> void:
		memory.focus = "CraftRecipe"
		refresh_requested.emit())
	var recipe_id: String = recipe_selector.get_selected_metadata()
	var selectors: Array[OptionButton] = []
	var min_skill: int = GameCatalog.RECIPES[recipe_id].get("min_skill", 1)
	var skilled: bool = state.data.skills.carpentry >= min_skill
	var possible := true
	for group in GameCatalog.RECIPES[recipe_id].groups:
		var amount := GameCatalog.amount(recipe_id, group)
		UiHelpers.label(card, GameCatalog.GROUP_NAMES[group] + (" · ein Posten" if amount == 1 else " · zwei gleiche Posten"), 18, true)
		var choices: Array = []
		var names: Array = []
		for material_row in GameCatalog.ALL_MATERIAL_ROWS:
			var id: String = material_row[0]
			if material_row[4] == group and state.data.inventory.materials.get(id, 0) >= amount:
				choices.append(id)
				names.append("%s · %s · Lager: %d" % [material_row[1], UiHelpers.WORLD_NAMES[material_row[2]], state.data.inventory.materials[id]])
		selectors.append(_select(card, "Material_" + group, choices, names))
		possible = possible and not choices.is_empty()
	var preview := FurnitureArt.new()
	preview.name = "CraftPreview"
	preview.custom_minimum_size = Vector2(180, 190)
	line.add_child(preview)
	var special := UiHelpers.label(panel, "Einzelstück · Ein Verkauf, keine Nachproduktion. Die Materialien sind bereits bezahlt.", 18)
	special.add_theme_color_override("font_color", Color("8c4a12"))
	var update := func(_index: int) -> void:
		var chosen: Array = []
		for selector in selectors:
			if not selector.disabled:
				chosen.append(selector.get_selected_metadata())
		preview.prototype = {"recipe_id": recipe_id, "material_ids": chosen}
		special.visible = TradeRules.is_unique(preview.prototype)
		preview.modulate.a = 1.0 if possible else 0.48
	for selector in selectors:
		selector.item_selected.connect(update)
	update.call(0)
	var build := UiHelpers.button(panel, "Herstellen und einlagern", "CraftButton", func() -> void:
		command_requested.emit("craft", [recipe_id, preview.prototype.material_ids]))
	build.disabled = not possible or not skilled
	if not skilled:
		UiHelpers.label(panel, "Für den Bau brauchst du Tischlern auf Stufe %d." % min_skill, 18, true)
	if not possible:
		UiHelpers.label(panel, "Es fehlen passende Materialien. Sägewerk, Schmied und Schneider liefern ins gemeinsame Lager.", 18, true)
	else:
		UiHelpers.label(panel, "Keine zusätzliche Geldgebühr. Das fertige Exemplar findest du unter Lager und Auslage.", 18, true)

func _prototype_details(parent: Node, id: String) -> void:
	var prototype: Dictionary = state.data.prototypes[id]
	var materials: Array[String] = []
	for material_id in prototype.material_ids:
		materials.append(GameCatalog.name_for(material_id))
	UiHelpers.label(parent, id + " · " + " + ".join(materials), 18, true)
	if TradeRules.is_unique(prototype):
		UiHelpers.label(parent, "Einzelstück · Einmaliger Verkauf zum vollen Preis. Kein weiterer Materialabzug.", 18)
	else:
		var costs := TradeRules.costs(prototype, state)
		UiHelpers.label(parent, "Je zusätzlichem Verkauf: %s + %s · Tageslimit: %d" % [UiHelpers.money(costs.eur_cent), UiHelpers.money(costs.fantasy_pfennig, true), TradeRules.limit(prototype)], 18)
	if prototype.analyzed:
		_analysis(parent, id)
	else:
		var analyze_button := UiHelpers.button(parent, "Exemplar analysieren", "Analyze_" + id, func() -> void: command_requested.emit("analyze", [id]), true)
		analyze_button.disabled = state.data.skills.analysis < 1
		if analyze_button.disabled:
			analyze_button.tooltip_text = "Analyse in der Fantasybibliothek erlernen."

func _analysis(parent: Node, id: String) -> void:
	var piece: Dictionary = state.data.prototypes[id]
	var real := TradeRules.value_trend(piece, "real", state)
	var magic := TradeRules.value_trend(piece, "fantasy", state)
	UiHelpers.label(parent, "Analyse · Wert: %s / %s" % [UiHelpers.money(real.current), UiHelpers.goldmark(magic.current)], 20)
	if real.change or magic.change:
		var trend := "Anfangswert %s / %s · Der Importaufschlag sinkt mit der Gewöhnung." % [UiHelpers.money(real.initial), UiHelpers.goldmark(magic.initial)]
		UiHelpers.label(parent, trend, 17, true).name = "ValueTrend"
	else:
		UiHelpers.label(parent, "Der Wert entspricht dem Anfangswert.", 17, true)
	UiHelpers.small_button(parent, "Wert und Absatz im Werkstattbuch", "JournalItem_" + id,
		journal_requested.emit.bind(id)).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN

func _warehouse() -> void:
	if not state.data.restoration.finds.is_empty():
		UiHelpers.small_button(_body, "Fundstücke an der Werkbank ansehen", "WarehouseFinds", func() -> void:
			memory.bench_tab = "Fundstücke"
			_change_tab("Werkbank"))
	var materials := _card("Gemeinsamer Materialbestand")
	var lines: Array[String] = []
	for row in GameCatalog.ALL_MATERIAL_ROWS:
		if state.data.inventory.materials.has(row[0]):
			lines.append("%s × %d · %s" % [row[1], state.data.inventory.materials[row[0]], UiHelpers.WORLD_NAMES[row[2]]])
	UiHelpers.label(materials, "Noch keine Materialien eingelagert." if lines.is_empty() else "\n".join(lines), 20)
	if not lines.is_empty():
		UiHelpers.label(materials, "Reguläre Rohstoffe kannst du beim ursprünglichen Händler verkaufen. Marktwaren sind vom Rückkauf ausgenommen.", 18, true)
	for recipe_id in GameCatalog.RECIPES:
		var ids: Array = state.data.inventory.prototype_ids.filter(func(id: String) -> bool: return state.data.prototypes[id].recipe_id == recipe_id)
		if ids.is_empty():
			continue
		UiHelpers.label(_body, "%s · %d Exemplare" % [GameCatalog.name_for(recipe_id), ids.size()], 22)
		for id in ids:
			var card := _card(GameCatalog.name_for(recipe_id))
			var line := _row(card)
			var art := FurnitureArt.new()
			art.custom_minimum_size = Vector2(112, 122)
			art.prototype = state.data.prototypes[id]
			line.add_child(art)
			_prototype_details(UiHelpers.column(line, 6), id)
	if state.data.inventory.prototype_ids.is_empty():
		UiHelpers.label(_body, "Keine gebauten Exemplare im Lager. Unter Herstellen kannst du eines bauen.", 20, true)
	UiHelpers.label(_body, "Zum Ausstellen öffne die Auslage und wähle einen freien Platz.", 18, true)

func _display() -> void:
	JournalView.show_encounter(self)
	var studio := WorkshopView.new()
	studio.name = "WorkshopView"
	studio.state = state
	studio.world_id = world_id
	_body.add_child(studio)
	CustomerView.invite(self, studio)
	ShopVisitor.invite_spirit(self, studio)
	FestivalView.decorate(studio, state, world_id)
	studio.slot_selected.connect(_edit_slot)
	UiHelpers.label(_body, "Platz 1 erhält zuerst Produktionsgeld. Einnahmen werden erst nach allen Plätzen gutgeschrieben.", 18, true)
	for index in range(3):
		var slot: Variant = state.data.worlds[world_id].display[index]
		var card := _card("Platz %d · %s" % [index + 1, "Frei" if slot == null else GameCatalog.name_for(state.data.prototypes[slot.prototype_id].recipe_id)])
		if slot == null:
			var choices: Array = state.data.inventory.prototype_ids
			if choices.is_empty():
				UiHelpers.label(card, "Für diesen Platz fehlt noch ein Möbelstück im Lager.", 18, true)
				UiHelpers.small_button(card, "Zur Herstellung", "BuildForSlot_%d" % index, _change_tab.bind("Herstellen"))
				continue
			var labels: Array = []
			for id in choices:
				var item: Dictionary = state.data.prototypes[id]
				var wood := ""
				for material_id in item.material_ids:
					if GameCatalog.material(material_id).group == "wood":
						wood = GameCatalog.name_for(material_id) + " · "
						break
				labels.append(("Einzelstück · " if TradeRules.is_unique(item) else "") + GameCatalog.name_for(item.recipe_id) + " · " + wood + id)
			var selector := _select(card, "SlotChoice_%d" % index, choices, labels)
			var row := _row(card)
			var price := _price_input(row, "SlotPrice_%d" % index)
			UiHelpers.button(row, "Ausstellen", "Exhibit_%d" % index, func() -> void: command_requested.emit("exhibit", [selector.get_selected_metadata(), index, parse_price(price.text)]))
		else:
			_prototype_details(card, slot.prototype_id)
			var row := _row(card)
			var price := _price_input(row, "OfferPrice_%d" % index, _price_text(slot.price_minor))
			UiHelpers.button(row, "Preis setzen", "Price_%d" % index, func() -> void: command_requested.emit("set_price", [index, parse_price(price.text)]))
			UiHelpers.button(row, "Ins Lager", "Withdraw_%d" % index, func() -> void: command_requested.emit("withdraw", [index]), true)
			_offer_price_hint(card, price, index, slot.price_minor)
	UiHelpers.label(_body, "Ohne Geld für ein weiteres Stück kann bei Nachfrage der Prototyp selbst verkauft werden. Die Nachfrage erfährst du im Tagesabschluss.", 18, true)

func _edit_slot(index: int) -> void:
	var field := find_child("OfferPrice_%d" % index, true, false) as Control
	if field == null:
		field = find_child("SlotChoice_%d" % index, true, false) as OptionButton
	if field == null:
		field = find_child("BuildForSlot_%d" % index, true, false) as Button
	field.grab_focus()
	var card := field.get_parent()
	if card is HBoxContainer:
		card = card.get_parent()
	_scroll.ensure_control_visible(card)

func _market() -> void:
	RivalView.show_rivals(self)

func _order() -> void:
	var order: Dictionary = state.data.worlds[world_id].order
	if order.is_empty():
		return
	var card := _card("Bestellung bis einschließlich Tag %d" % order.due)
	var fantasy := world_id == "fantasy"
	var line := _row(card)
	var art := FurnitureArt.new()
	art.custom_minimum_size = Vector2(150, 155)
	art.prototype = {"recipe_id": order.recipe_id, "material_ids": [order.material_id]}
	line.add_child(art)
	var info := UiHelpers.column(line, 8)
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	UiHelpers.label(info, MarketCalendar.order_text(order) + " · Nägel oder Beschläge frei wählbar", 21)
	UiHelpers.label(info, "Gesamtpreis %s · Vorschuss %s" % [UiHelpers.money(order.total, fantasy), UiHelpers.money(order.advance, fantasy)], 18, true)
	UiHelpers.label(info, "Bei Lieferung bekommst du noch " + UiHelpers.money(order.total - order.advance, fantasy) + ".", 19)
	if WeeklyMarket.can_deliver(state, world_id):
		var matches: Array = []
		var labels: Array = []
		for id in state.data.inventory.prototype_ids:
			var item: Dictionary = state.data.prototypes[id]
			if WeeklyMarket.matches(item, order):
				matches.append(id)
				labels.append(_piece_name(id))
		if matches.is_empty():
			UiHelpers.label(card, "Im Lager fehlt das bestellte Stück. Baue es im eigenen Laden oder nimm es aus der Auslage zurück.", 19)
			if location_id == "shop":
				if not state.data.inventory.materials.has(order.material_id):
					UiHelpers.label(card, "Dir fehlt " + GameCatalog.name_for(order.material_id) + " für den Auftrag.", 18)
				else:
					UiHelpers.small_button(card, "Rezept und Holz auswählen", "CraftForOrder", func() -> void:
						memory.CraftRecipe = order.recipe_id
						memory.Material_wood = order.material_id
						_change_tab("Herstellen"))
		else:
			var selector := _select(card, "DeliveryChoice", matches, labels)
			UiHelpers.button(card, "Aus dem Lager liefern", "DeliverOrder", func() -> void:
				command_requested.emit("deliver_order", [selector.get_selected_metadata()]))
	else:
		UiHelpers.label(card, "Ab morgen kannst du im eigenen Laden oder am nächsten Markt liefern, solange die Frist läuft.", 19)
	UiHelpers.label(card, "Verpasst du die Frist, leidet dein Ansehen bei den örtlichen Händlern.", 18, true)


func _piece_name(id: String) -> String:
	var piece := WeeklyMarket.piece(state, id)
	if id in state.data.restoration.finds:
		return RestorationView.label_for(state, id)
	var parts: Array[String] = [GameCatalog.name_for(piece.recipe_id)]
	for material_id in piece.material_ids:
		parts.append(GameCatalog.name_for(material_id))
	parts.append(id)
	return " · ".join(parts)
