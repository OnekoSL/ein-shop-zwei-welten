class_name RivalView
extends RefCounted
## The shop and the weekly market share the same local offers and requests.

const SHEET := "res://assets/konkurrenz.png"
const GREEN := Color("206248")
const VIOLET := Color("643f84")


static func portrait(parent: Control, world: String, index: int, side: int) -> void:
	var image := AtlasTexture.new()
	image.atlas = load(SHEET)
	var cell := image.atlas.get_size() / 2.0
	image.region = Rect2(Vector2(index, 1 if world == "fantasy" else 0) * cell, cell).grow(-2)
	var photo := TextureRect.new()
	photo.texture = image
	photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	photo.name = "RivalPortrait_%d" % index
	photo.custom_minimum_size = Vector2(side, side)
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	photo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(photo)


static func show_rivals(view: TradeView) -> void:
	var world := view.world_id
	ChanceView.show_encounter(view)
	var request := RivalRules.decision(view.state, world)
	if not request.is_empty():
		_request(view, request)
	var sale := RivalRules.promotion(view.state, world)
	if not sale.is_empty():
		var note := UiHelpers.label(view._body,
			"Nur heute · %s gibt %d %% Rabatt auf %s. Dein meistverkauftes Modell der letzten sieben Tage · %s (%d Stück)." % [
				sale.name, sale.percent, GameCatalog.CATEGORY_NAMES[sale.category], GameCatalog.name_for(sale.recipe_id), sale.units], 20)
		note.name = "RivalPromotion"
		note.add_theme_color_override("font_color", VIOLET if world == "fantasy" else GREEN)
	var columns := view._row(view._body)
	for index in 2:
		_store(view, columns, index, sale)
	var message := "Läuft ein Modell besonders gut, kann die Konkurrenz es nachbauen. Die Preisklasse bleibt gleich. Bei gutem Verhältnis fallen Rabatte kleiner aus."
	if view.location_id == "shop":
		message += " Auf dem Wochenmarkt kannst du mit beiden sprechen."
	UiHelpers.label(view._body, message, 17, true)


static func _store(view: TradeView, parent: Control, index: int, sale: Dictionary) -> void:
	var world := view.world_id
	var fantasy := world == "fantasy"
	var local: Dictionary = view.state.data.worlds[world]
	var person: Dictionary = RivalRules.PEOPLE[world][index]
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"ItemPanel"
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(panel)
	if fantasy:
		var paper := panel.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
		paper.bg_color = Color("faf6fd")
		paper.border_color = Color("8874a4")
		panel.add_theme_stylebox_override("panel", paper)
	var body := UiHelpers.column(panel, 9)
	var identity := view._row(body)
	portrait(identity, world, index, 112)
	var names := UiHelpers.column(identity, 4)
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	var heading := UiHelpers.label(names, person.name, 26)
	heading.add_theme_color_override("font_color", VIOLET if fantasy else GREEN)
	UiHelpers.label(names, RivalRules.STORES[index], 19)
	var bond := UiHelpers.label(names, RivalRules.relationship(local.rivals.relations[index]), 17, true)
	bond.name = "RivalRelation_%d" % index
	body.add_child(HSeparator.new())
	for category in GameCatalog.MARKET:
		var offer: Dictionary = MarketRules.competitors(world, category, view.state)[index]
		var price_row := view._row(body)
		var product := UiHelpers.label(price_row, GameCatalog.name_for(offer.recipe_id), 18)
		product.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if offer.has("model_name"):
			product.text += "\n„%s“" % offer.model_name
			product.name = "RivalModel_%d" % index
		var amount := UiHelpers.label(price_row, UiHelpers.money(offer.price, fantasy), 18)
		amount.name = "RivalPrice_%d_%s" % [index, category]
		amount.autowrap_mode = TextServer.AUTOWRAP_OFF
		if sale.get("index") == index and sale.category == category:
			product.text += "  −%d %%" % sale.percent
			product.add_theme_color_override("font_color", GREEN)
			amount.add_theme_color_override("font_color", GREEN)
	var development := RivalRules.development(view.state, world, index)
	if not development.is_empty():
		var detail := view._row(body)
		var art := FurnitureArt.new()
		art.name = "RivalDesignArt_%d" % index
		art.prototype = RivalRules.preview(view.state, world, index)
		art.custom_minimum_size = Vector2(90, 90)
		art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		detail.add_child(art)
		var note := UiHelpers.label(detail, development, 17, true)
		note.name = "RivalDevelopment_%d" % index
		note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(HSeparator.new())
	var spoken: bool = local.rivals.talked[index] == local.day
	var memory := ChanceRules.recollection(view.state, world, index)
	var words: String = person.intro if memory.is_empty() else memory
	if spoken:
		var relation: int = local.rivals.relations[index]
		words = person.friendly if relation >= 2 else (person.reserved if relation <= 0 else person.talk)
	var line := UiHelpers.label(body, "„%s“" % words, 17, true)
	line.name = "RivalWords_%d" % index
	line.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if view.location_id == "weekly":
		var caption := "Heute schon gesprochen" if spoken else "Mit %s sprechen" % person.name
		var talk := UiHelpers.small_button(body, caption, "RivalTalk_%d" % index,
			view.command_requested.emit.bind("talk_rival", [index]), spoken)
		talk.disabled = spoken


static func _request(view: TradeView, request: Dictionary) -> void:
	var card := view._card(request.title)
	var row := view._row(card)
	portrait(row, view.world_id, request.index, 102)
	var words := UiHelpers.column(row, 5)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	UiHelpers.label(words, request.name + "  ·  " + RivalRules.STORES[request.index], 20)
	if not request.choice.is_empty():
		UiHelpers.label(words, "„%s“" % request.reply, 19).name = "RivalReply"
		return
	UiHelpers.label(words, "„%s“" % request.story, 19).name = "RivalStory"
	var stock: int = view.state.data.inventory.materials.get(request.material_id, 0)
	var material := GameCatalog.name_for(request.material_id)
	UiHelpers.label(words, "%s  ·  %d Posten benötigt  ·  %d im Lager" % [material, request.quantity, stock], 17, true)
	var choices := view._row(card)
	var magic := view.world_id == "fantasy"
	for choice in ["fair", "premium", "decline"]:
		var title := "Ablehnen"
		if choice == "fair":
			title = "Zum Einkaufspreis\n" + UiHelpers.money(request.amount, magic)
		elif choice == "premium":
			title = "Mit Aufpreis\n" + UiHelpers.money(request.premium, magic)
		var button := UiHelpers.small_button(choices, title, "RivalChoice_" + choice,
			view.command_requested.emit.bind("answer_rival", [choice]), choice != "fair")
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.disabled = stock < request.quantity and choice != "decline"
	var tip := "Hilfe zum regulären Wochenpreis stärkt euer Verhältnis. Ein Aufpreis oder eine Absage belastet es."
	if stock < request.quantity:
		tip = "Für die Lieferung fehlen %d Posten. Eine Absage belastet euer Verhältnis." % (request.quantity - stock)
	UiHelpers.label(card, tip + " Du kannst die Bitte auch unbeantwortet lassen.", 17, true)
