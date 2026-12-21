class_name EnchantmentView
extends VBoxContainer
## Previews only affect this reading page. The session receives one final choice.
signal command_requested(action: String, arguments: Array)

var state: GameState
var world := "real"
var selection := ""
var _art: SpellArt
var _nav := {}
var _before: Button
var _after: Button
var _sound: Button
var _scroll: ScrollContainer
var _body: VBoxContainer
var _choice := -1
var _accent: Color


func _ready() -> void:
	size_flags_vertical = SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 13)
	_accent = MarketCalendar.PURPLE if world == "fantasy" else MarketCalendar.GREEN
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	add_child(row)
	var ids: Array = EnchantmentRules.IDS[world].duplicate()
	ids.append("fern")
	for id in ids:
		var caption := "Omas Farnblatt"
		if id != "fern":
			var job: Dictionary = EnchantmentRules.JOBS[id]
			caption = job.short + "  ·  " + job.spell
			if state.data.magic.jobs.has(id):
				caption += " · fertig"
		_nav[id] = _button(row, caption, "Magic_" + id, _turn.bind(id))
	var spread := HBoxContainer.new()
	spread.size_flags_vertical = SIZE_EXPAND_FILL
	spread.add_theme_constant_override("separation", 20)
	add_child(spread)
	var left := UiHelpers.column(spread, 12)
	_art = SpellArt.new()
	_art.name = "SpellArt"
	_art.size_flags_vertical = SIZE_EXPAND_FILL
	left.add_child(_art)
	var toolbar := HBoxContainer.new()
	toolbar.add_theme_constant_override("separation", 8)
	left.add_child(toolbar)
	_before = _button(toolbar, "Vorher", "MagicBefore", _compare.bind(false))
	_after = _button(toolbar, "Nachher", "MagicAfter", _compare.bind(true))
	_sound = _button(toolbar, "Anhören", "MagicSound", _art.listen)
	var panel := UiHelpers.panel(spread)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	UiHelpers.keyboard_scroll(_scroll)
	panel.add_child(_scroll)
	_body = UiHelpers.column(_scroll, 11)
	_body.size_flags_vertical = SIZE_EXPAND_FILL
	_body.alignment = ALIGNMENT_CENTER
	if selection not in ids:
		selection = EnchantmentRules.reunion(state, world)
		if FernStory.stage(state, world) in ["touch", "answer"]:
			selection = "fern"
		if selection.is_empty():
			selection = ids[0] if not state.data.magic.jobs.has(ids[0]) else ids[1]
	_turn(selection)


func _button(parent: Control, caption: String, key: String, action: Callable, secondary := true) -> Button:
	var btn := UiHelpers.small_button(parent, caption, key, action, secondary)
	btn.custom_minimum_size.y = 48
	btn.size_flags_horizontal = SIZE_EXPAND_FILL
	return btn


func _turn(id: String) -> void:
	selection = id
	_choice = -1
	for key in _nav:
		UiHelpers.style_small_button(_nav[key], key != id)
		_nav[key].custom_minimum_size.y = 48
	if id != "fern" and state.data.magic.jobs.has(id):
		_choice = state.data.magic.jobs[id].choice
	if id == "fern" and FernStory.stage(state, world) in ["answer", "done"]:
		_choice = state.data.magic.fern.get("choice", 0)
	if id == "fern" and state.data.journal.has("_fern_touch"):
		_choice = 0
	_render()


func _compare(after: bool) -> void:
	_art.show_piece(selection, _choice if after else -1)
	_before.disabled = not after
	_after.disabled = after or _choice < 0
	_sound.disabled = not after


func _render() -> void:
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	_scroll.scroll_vertical = 0
	_compare(_choice >= 0)
	if selection == "fern":
		_fern()
	else:
		_commission()


func _title(kicker: String, heading: String) -> void:
	UiHelpers.label(_body, kicker, 18, true)
	UiHelpers.label(_body, heading, 28).add_theme_color_override("font_color", _accent)


func _fern() -> void:
	var stage := FernStory.stage(state, world)
	_title("Nachklang   ·   Omas Werkstattbuch", "Das silberne Farnblatt")
	UiHelpers.label(_body, FernStory.prompt(state, world), 20).name = "FernScene"
	if stage == "touch":
		UiHelpers.label(_body, "Zwei Farnblätter aus Omas Werkstattbuch", 18, true)
		_button(_body, "Die Blätter auf die Bank legen", "TouchFern", command_requested.emit.bind("fern_step", [-1]), false)
	elif stage == "answer":
		_button(_body, "Nach Oma rufen", "FernCall", command_requested.emit.bind("fern_step", [0]), false)
		_button(_body, "Den Gast begrüßen", "FernWelcome", command_requested.emit.bind("fern_step", [1]), false)


func _commission() -> void:
	var job: Dictionary = EnchantmentRules.JOBS[selection]
	var record: Dictionary = state.data.magic.jobs.get(selection, {})
	_title(job.spell + "   ·   " + job.piece, job.title)
	if not record.is_empty():
		UiHelpers.label(_body, "%s   ·   Tag %d" % [job.options[record.choice], record.day], 18, true)
		UiHelpers.label(_body, EnchantmentRules.note(state, selection), 20).name = "MagicResult"
		if not record.followup and record.day < state.data.worlds[world].day:
			UiHelpers.label(_body, "Wiedersehen", 19).add_theme_color_override("font_color", _accent)
			UiHelpers.label(_body, job["return"][record.choice], 20).name = "MagicReunion"
		return
	if _choice < 0:
		var history := EnchantmentRules.memory(state, selection)
		if not history.is_empty():
			UiHelpers.label(_body, history, 18, true)
		UiHelpers.label(_body, job.request, 20)
		if state.data.skills.enchant != 1:
			UiHelpers.label(_body, "Lerne in der Fantasybibliothek einmal kostenlos Verzauberung. Die Auftraggeber bringen die Werkstücke und das Material mit.", 19, true)
			return
		if EnchantmentRules.busy(state, world):
			UiHelpers.label(_body, "Heute hast du schon ein Einzelstück verzaubert. Komm beim nächsten Ladenbesuch wieder.", 19, true)
			return
		UiHelpers.label(_body, "Wähle eine Vorschau. Dabei verbrauchst du noch nichts.", 18, true)
		for i in 2:
			_button(_body, job.options[i], "MagicPreview_%d" % i, _preview.bind(i), false)
	else:
		UiHelpers.label(_body, job.options[_choice], 22)
		UiHelpers.label(_body, job.preview[_choice], 20)
		UiHelpers.label(_body, "1 × %s mitgebracht   ·   Kein Verbrauch aus deinem Lager" % job.material, 18, true)
		_button(_body, "Verzaubern und übergeben", "MagicConfirm", command_requested.emit.bind("enchant_piece", [selection, _choice]), false)
		_button(_body, "Andere Variante wählen", "MagicCancel", _cancel)


func _preview(option: int) -> void:
	_choice = option
	_render()
	# Moving focus back to a safe control prevents an accidental second confirm.
	_before.grab_focus.call_deferred()


func _cancel() -> void:
	var from := _choice
	_turn(selection)
	var back := _body.get_node_or_null("MagicPreview_%d" % from) as Button
	if back:
		back.grab_focus.call_deferred()
