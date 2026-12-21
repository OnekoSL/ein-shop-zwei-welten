class_name JournalView
extends VBoxContainer
## The journal reads a snapshot. Opening a page never mutates an unfinished day.

const SCRIPT_FONT := preload("res://assets/Kalam-Regular.ttf")
const INK := Color("244537")
const HONEY := Color("875323")
const PAPER := Color("fff9e9")
var state: GameState
var piece_id := ""
var show_new_pages := false
var _notes: Array[Dictionary]
var _items: Dictionary
var _readings := false
var _nav: VBoxContainer
var _sheet: PanelContainer
var _page_list: VBoxContainer
var _buttons := {}
var _tabs: Array[Button] = []


static func show_encounter(view: TradeView) -> void:
	var scene := JournalRules.encounter(view.state, view.world_id)
	if scene.is_empty():
		return
	var card := view._card(scene.title)
	card.name = "StoryCard"
	var row := view._row(card)
	var photo := TextureRect.new()
	photo.name = "StoryPortrait"
	photo.custom_minimum_size = Vector2(134, 134)
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	photo.texture = CustomerView.portrait(view.world_id, scene.index, scene.mood)
	row.add_child(photo)
	var words := UiHelpers.column(row, 6)
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	var detail: String = "Platz %d" % (scene.slot + 1) if scene.status == "question" else scene.bond
	UiHelpers.label(words, "%s  ·  %s  ·  %s" % [scene.name, scene.role, detail], 18, true)
	UiHelpers.label(words, "„%s“" % scene.story, 20).name = "StoryText"
	if scene.status != "question":
		return
	var actions := view._row(card)
	var answers := {"show": "Handwerk vorführen", "evade": "Ausweichen", "withdraw": "Stück ins Lager legen"}
	for choice in JournalRules.CHOICES:
		var action := UiHelpers.small_button(actions, answers[choice], "StoryChoice_" + choice,
			view.command_requested.emit.bind("answer_story", [choice]), choice != "show")
		action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiHelpers.label(card, "Du kannst die Frage offenlassen. Im Lager steht das Stück heute nicht zum Verkauf.", 17, true)


func _ready() -> void:
	size_flags_vertical = SIZE_EXPAND_FILL
	_notes = JournalRules.pages(state)
	_items = JournalAnalysis.collect(state)
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 20)
	split.size_flags_vertical = SIZE_EXPAND_FILL
	add_child(split)
	_nav = UiHelpers.column(split, 14)
	_nav.size_flags_horizontal = SIZE_FILL
	_nav.custom_minimum_size.x = 322
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	_nav.add_child(bar)
	for label in ["Erinnerungen", "Warenanalyse"]:
		var button := UiHelpers.small_button(bar, label, "Journal_" + label, _mode.bind(label == "Warenanalyse"))
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		_tabs.append(button)
	var sidebar := _scroll(_nav)
	_page_list = UiHelpers.column(sidebar, 7)
	_sheet = PanelContainer.new()
	_sheet.size_flags_horizontal = SIZE_EXPAND_FILL
	_sheet.size_flags_vertical = SIZE_EXPAND_FILL
	var paper := StyleBoxFlat.new()
	paper.bg_color = PAPER
	paper.border_color = Color("805837")
	paper.set_border_width_all(2)
	paper.border_width_left = 12
	paper.set_corner_radius_all(10)
	paper.set_content_margin_all(28)
	paper.content_margin_left = 58
	paper.content_margin_right = 36
	paper.shadow_color = Color(0.25, 0.18, 0.1, 0.18)
	paper.shadow_size = 6
	_sheet.add_theme_stylebox_override("panel", paper)
	split.add_child(_sheet)
	_sheet.draw.connect(_binding)
	var selected: Dictionary = state.data.prototypes.get(piece_id, {})
	if selected.get("analyzed", false):
		var code := JournalAnalysis.key(selected)
		_items[code].id = piece_id
		_mode(true, code)
	else:
		_mode(false)


func _binding() -> void:
	var h := _sheet.size.y
	var x := _sheet.size.x - 70.0
	_sheet.draw_line(Vector2(41, 5), Vector2(41, h - 5), Color("e9cfaf"), 1.5)
	for y in range(52, int(h - 12), 60):
		_sheet.draw_circle(Vector2(25, y), 5, Color("795436"), true, -1.0, true)
		_sheet.draw_line(Vector2(3, y), Vector2(26, y), Color("cc9d56"), 4, true)
	var ribbon := PackedVector2Array([Vector2(x, 0), Vector2(x + 34, 0), Vector2(x + 34, 61), Vector2(x + 17, 49), Vector2(x, 61)])
	_sheet.draw_colored_polygon(ribbon, Color("a14039"))
	_sheet.draw_circle(Vector2(x + 17, 25), 6, Color("f5cd85"), false, 2, true)


func _scroll(parent: Control) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiHelpers.keyboard_scroll(scroll)
	parent.add_child(scroll)
	return scroll


func _clear(parent: Node) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()


func _mode(readings: bool, target := "") -> void:
	_readings = readings
	_clear(_page_list)
	_buttons.clear()
	for i in 2:
		UiHelpers.style_small_button(_tabs[i], i != int(readings))
	if readings:
		for key in _items:
			var item: Dictionary = _items[key]
			var label: String = GameCatalog.name_for(item.piece.recipe_id) + "  ·  " + (item.id if not item.id.is_empty() else "Archiv")
			var button := _tab(key, label + "\n" + _materials(item.piece), "JournalProduct_%d" % _buttons.size())
			button.tooltip_text = _materials(item.piece)
		if target.is_empty() and not _buttons.is_empty():
			target = _buttons.keys()[0]
	else:
		for i in _notes.size():
			var note: Dictionary = _notes[i]
			var heading: String = RestorationStories.JOBS.door.title if note.id == "restored_door" else note.title
			_tab(note.id, "%02d    %s" % [i + 1, heading], "Page_" + note.id).tooltip_text = note.title
		if not _notes.is_empty():
			target = _notes.back().id
			if show_new_pages and target == "epilogue" and _notes.size() > 1:
				target = _notes[-2].id
			if target == "fern_answer" and state.data.journal.pages.get("fern_door") == state.data.journal.pages.fern_answer:
				target = "fern_door"
			# Papers recovered together should open at the first new clue.
			if target in ArchiveStory.PAGES:
				for id in ArchiveStory.PAGES:
					if state.data.journal.pages.get(id) == state.data.journal.pages[target]:
						target = id
						break
	_select(target)


func _tab(key: String, text: String, id: String) -> Button:
	var button := UiHelpers.small_button(_page_list, text, id, _select.bind(key))
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.clip_text = true
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.custom_minimum_size.y = 68 if _readings else 45
	_buttons[key] = button
	return button


func _select(key: String) -> void:
	for id in _buttons:
		UiHelpers.style_small_button(_buttons[id], key != id)
		_buttons[id].custom_minimum_size.y = 68 if _readings else 45
	if _buttons.has(key):
		_page_list.get_parent().ensure_control_visible.call_deferred(_buttons[key])
	_clear(_sheet)
	var body := UiHelpers.column(_scroll(_sheet), 12)
	body.size_flags_vertical = SIZE_EXPAND_FILL
	if _readings:
		if key.is_empty():
			_heading(body, "Warenanalyse", "Noch keine Messung")
			UiHelpers.label(body, "Lerne in der Fantasybibliothek Analyse und untersuche dann ein Möbel im Lager oder in der Auslage. Nach dem nächsten Angebot kannst du hier Wert, Preis und Absatz vergleichen.", 21)
		else:
			_analysis(body, _items[key])
		return
	if key.is_empty():
		_heading(body, "Omas Notizen", "Leere Seiten")
		_hand(body, "Mein Schatz,\n\nso manches Blatt in diesem Buch klebt noch am nächsten. Schau nach deinem ersten Verkauf, deinem ersten eigenen Möbelstück oder einem Besuch auf dem Markt wieder hinein.", 28)
		_hand(body, "Deine Oma", 30)
		return
	for i in _notes.size():
		if _notes[i].id == key:
			_note(body, _notes[i], i)
			return


func _heading(body: Control, heading: String, context: String) -> void:
	var eyebrow := UiHelpers.label(body, context, 16)
	eyebrow.add_theme_color_override("font_color", HONEY)
	var title := _hand(body, heading, 36)
	title.name = "JournalTitle"
	title.add_theme_color_override("font_color", INK)


func _hand(body: Control, text: String, pt: int) -> Label:
	var label := UiHelpers.label(body, text, pt)
	label.add_theme_font_override("font", SCRIPT_FONT)
	label.add_theme_color_override("font_color", Color("44352e"))
	return label


func _note(body: Control, note: Dictionary, index: int) -> void:
	var context := "SEITE %02d   /   OMAS ERBE" % (index + 1)
	var chapter := ArchiveStory.PAGES.find(note.id)
	if chapter >= 0:
		context = "SEITE %02d   /   RATHAUSMAPPE  %d VON 4   ·   TAG %d" % [index + 1, chapter + 1, note.day]
	elif note.day > 0:
		context = "SEITE %02d   /   %s   ·   TAG %d" % [index + 1, UiHelpers.WORLD_NAMES[note.world_id].to_upper(), note.day]
	_heading(body, note.title, context)
	if chapter >= 0:
		var lines: String = note.text
		if chapter == 0:
			# Keep the first lead in view alongside the illustration.
			var parts := lines.split("\n\n", true, 1)
			var lead := HBoxContainer.new()
			lead.add_theme_constant_override("separation", 20)
			body.add_child(lead)
			var intro := _hand(lead, parts[0], 24)
			intro.size_flags_horizontal = SIZE_EXPAND_FILL
			intro.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			var drawing := _memory(lead, "ArchiveMemory", "res://assets/omas-auftrag.png")
			drawing.size_flags_horizontal = SIZE_EXPAND_FILL
			drawing.size_flags_stretch_ratio = 1.4
			lines = parts[1]
		_hand(body, lines, 25).name = "JournalText"
		_archive_hint(body, chapter + 1)
		return
	if note.id in FernStory.PAGES:
		if note.id == "fern_touch":
			_memory(body, "FernMemory", "res://assets/farnblatt.png")
		_hand(body, note.text, 25).name = "JournalText"
		_fern_hint(body, note.id)
		return
	if note.id.begins_with("enchanted_"):
		_memory(body, "SpellMemory", "res://assets/zauber-%s.png" % note.id.trim_prefix("enchanted_"))
		_hand(body, note.text, 25).name = "JournalText"
		return
	if note.id == "restored_door":
		_memory(body, "GrandmaMemory", "res://assets/omas-erinnerung.png")
	var story := HBoxContainer.new()
	story.add_theme_constant_override("separation", 22)
	body.add_child(story)
	if note.person_id in SpiritGuests.IDS:
		SpiritView.portrait(story, note.person_id, Vector2(130, 170))
	elif not note.person_id.is_empty():
		var profiles: Array = RegularCustomers.PROFILES[note.world_id]
		var guest := profiles.find_custom(func(person): return person.id == note.person_id)
		var photo := TextureRect.new()
		photo.texture = CustomerView.portrait(note.world_id, guest, "happy" if note.id.ends_with("_return") else "neutral")
		photo.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		photo.custom_minimum_size = Vector2(122, 122)
		photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		photo.size_flags_vertical = SIZE_SHRINK_BEGIN
		story.add_child(photo)
	var text := _hand(story, note.text, 25 if note.id != "epilogue" else 23)
	text.name = "JournalText"
	text.size_flags_horizontal = SIZE_EXPAND_FILL
	if (note.person_id.is_empty() or note.person_id == "lumi") and note.id != "epilogue":
		_hand(body, "Deine Oma", 28).horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		if note.id == "restored_door":
			return
		if note.id == "swallow" and not state.data.journal.pages.has("lantern"):
			UiHelpers.label(body, "Im Laden kannst du unter „Andenken“ mit Oskar und Yuna die Laterne reparieren.", 17, true)
		if note.id == "lantern" and not state.data.journal.pages.has("first_visitor") and state.ending().is_empty():
			var day := SpiritGuests.next_day(state.data.worlds.fantasy.day, "lumi")
			if state.data.inheritance.is_empty() or day < InheritanceRules.DUE_DAY:
				var hint := "Die Messingschwalbe leuchtet ungewöhnlich hell. Lumi kommt an Tag %d in den Fantasyladen." % day
				if state.data.skills.communication == 0:
					hint += " Lerne in der Fantasybibliothek Kommunikation, um Lumi zu verstehen."
				UiHelpers.label(body, hint, 17, true)
		if note.id == "first_visitor" and not state.data.journal.pages.has("restored_door") and state.ending().is_empty() \
				and (state.data.inheritance.is_empty() or state.data.worlds.fantasy.day < InheritanceRules.DUE_DAY):
			var hint := "Unter der Theke im Fantasyladen klingt ein Brett hohl."
			if state.data.skills.repair == 0:
				hint += " Lerne zuerst Reparatur in der Fantasybibliothek."
			UiHelpers.label(body, hint + " Untersuche die kleine Tür an der Werkbank.", 17, true).name = "DoorHint"
		var picture := TextureRect.new()
		picture.texture = CityMap.texture_for(note.world_id, note.day)
		picture.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		picture.custom_minimum_size.y = 100
		picture.size_flags_vertical = SIZE_EXPAND_FILL
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		body.add_child(picture)


func _memory(body: Control, id: String, path: String) -> TextureRect:
	var memory := TextureRect.new()
	memory.name = id
	memory.texture = load(path)
	memory.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	memory.expand_mode = TextureRect.EXPAND_FIT_HEIGHT_PROPORTIONAL
	memory.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	memory.mouse_filter = MOUSE_FILTER_IGNORE
	body.add_child(memory)
	return memory


func _archive_hint(body: Control, next: int) -> void:
	if next >= ArchiveStory.PAGES.size():
		_fern_hint(body, "archive_3")
		return
	var id: String = ArchiveStory.PAGES[next]
	if _buttons.has(id):
		UiHelpers.small_button(body, "Weiterblättern", "NextArchive", _select.bind(id))
		return
	var day: int = state.data.worlds.real.day
	if not state.ending().is_empty() or (not state.data.inheritance.is_empty() and day >= InheritanceRules.DUE_DAY):
		return
	var event: String = YearEvents.IDS.real[next]
	var last := YearEvents.last_day("real", event)
	var hint := "Unsere Welt · Sag zwischen Tag %d und %d unter „Stadtgeschehen“ zu und hilf bis Tag %d." % [YearEvents.DAYS.real[next], last - 1, last]
	match YearEvents.status(state, "real", event):
		"waiting", "finish":
			hint = "Unsere Welt · Hilf bis Tag %d unter „Stadtgeschehen“." % last
		"late":
			hint = "Ab morgen liegt in unserer Welt ein weiteres Blatt in der Rathausmappe bereit."
		"missed":
			hint = "In unserer Welt liegt ein weiteres Blatt in der Rathausmappe bereit."
		"done":
			hint = "Das nächste Blatt kommt heute Abend ins Buch."
	if day > last and state.data.journal.has("_archive"):
		hint = "Das nächste Blatt kommt heute Abend ins Buch."
	UiHelpers.label(body, hint, 17, true).name = "ArchiveHint"


func _fern_hint(body: Control, id: String) -> void:
	var pages: Dictionary = state.data.journal.pages
	# A repaired door can reveal the extra scene before or after the choice.
	var seen := false
	for note in _notes:
		if note.id == id:
			seen = true
		elif seen and note.id in FernStory.PAGES:
			UiHelpers.small_button(body, "Weiter zu „%s“" % note.title, "NextFern", _select.bind(note.id))
			return
	if not state.ending().is_empty():
		return
	var available: bool = state.data.inheritance.is_empty() or state.data.worlds.fantasy.day < InheritanceRules.DUE_DAY
	var hint := ""
	if id == "archive_3":
		if state.data.inheritance.is_empty() or state.data.worlds.real.day < InheritanceRules.DUE_DAY:
			if state.data.skills.enchant == 1:
				hint = "Beide Farnblätter liegen bereit. Öffne in unserem Laden Werkbank → Verzaubern → Omas Farnblatt."
			elif available:
				hint = "Lerne in der Fantasybibliothek Verzauberung. Nimm dann die beiden Farnblätter zur Werkbank in unserer Welt mit."
	elif not pages.has("fern_answer"):
		var place := "im Fantasyladen" if available else "in unserem Laden"
		hint = "Ein Platz ist noch frei. Öffne %s Werkbank → Verzaubern → Omas Farnblatt." % place
	elif not pages.has("restored_door") and available:
		hint = "Wenn du die kleine Tür später reparierst, kannst du noch eine Erinnerung entdecken."
	if not hint.is_empty():
		UiHelpers.label(body, hint, 17, true).name = "FernHint"


static func _materials(piece: Dictionary) -> String:
	var words: Array[String] = []
	for id in piece.material_ids:
		words.append(GameCatalog.name_for(id))
	return " + ".join(words)


func _analysis(body: Control, item: Dictionary) -> void:
	_heading(body, GameCatalog.name_for(item.piece.recipe_id), "ANALYSE   /   " + ("ARCHIV" if item.id.is_empty() else item.id))
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 18)
	body.add_child(top)
	var art := FurnitureArt.new()
	art.prototype = item.piece
	art.custom_minimum_size = Vector2(110, 108)
	top.add_child(art)
	var intro := UiHelpers.column(top, 6)
	intro.alignment = BoxContainer.ALIGNMENT_CENTER
	UiHelpers.label(intro, _materials(item.piece), 21)
	UiHelpers.label(intro, "Die Werte beziehen sich auf dieselbe Bauweise. Mit der Gewöhnung kann der Importaufschlag sinken.", 17, true)
	for world in GameState.WORLDS:
		var stats := JournalAnalysis.summary(item, world, state)
		var magic: bool = world == "fantasy"
		body.add_child(HSeparator.new())
		var heading := UiHelpers.label(body, "%s    ·    Heute %s" % [UiHelpers.WORLD_NAMES[world], UiHelpers.money(stats.current, magic)], 22)
		heading.name = "JournalValue_" + world
		heading.add_theme_color_override("font_color", MarketCalendar.PURPLE if magic else INK)
		var original := "Anfangswert " + UiHelpers.money(stats.initial, magic)
		if stats.last.is_empty():
			UiHelpers.label(body, original + "    ·    Noch kein Angebot mit Analyse erfasst.", 18, true)
			continue
		var old := UiHelpers.money(stats.last.worth, magic)
		UiHelpers.label(body, "%s    ·    Letzter Wert %s an Tag %d" % [original, old, stats.last.day], 18)
		var count := "ein Angebot" if stats.offers == 1 else "%d Angebote" % stats.offers
		UiHelpers.label(body, "Seit der Analyse   ·   %s   ·   %d Stück verkauft" % [count, stats.total], 18, true)
		var entries: Array = item[world]
		for index in mini(entries.size(), 5):
			var row: Dictionary = entries[index]
			var place := "Markt" if row.location == "weekly" else "Laden"
			var label := UiHelpers.label(body, "Tag %d   ·   %s   ·   Preis %s   ·   %d verkauft" % [row.day, place, UiHelpers.money(row.price, magic), row.units], 17)
			label.name = "JournalOffer_%s_%d" % [world, index]
		if entries.size() > 5:
			UiHelpers.label(body, "Die fünf jüngsten Angebote sind hier abgedruckt. Alle Buchungen stehen im Geschäftsbuch.", 16, true)
