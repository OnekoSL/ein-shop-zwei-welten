class_name YearView
extends VBoxContainer
## The calendar is also a read-only album outside a visit.
signal command_requested(action: String, arguments: Array)

const SHORT := {"real": ["Rathaus", "Stadtjubiläum", "Hochwasser", "Kinderheim"],
	"fantasy": ["Waldgeister", "Königsbesuch", "Drache", "Sternennacht"]}
var state: GameState
var visiting := ""
var world := "real"
var selection := ""
var _tabs := {}
var _dates := {}
var _picture: TextureRect
var _caption: Label
var _scroll: ScrollContainer
var _page: VBoxContainer


func _ready() -> void:
	size_flags_vertical = SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 13)
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 8)
	add_child(nav)
	for id in GameState.WORLDS:
		_tabs[id] = UiHelpers.small_button(nav, UiHelpers.WORLD_NAMES[id], "YearTab_" + id, _choose.bind(id))
	nav.add_child(VSeparator.new())
	for i in 4:
		var tab := UiHelpers.small_button(nav, "", "YearDate_%d" % i, _turn.bind(i))
		tab.size_flags_horizontal = SIZE_EXPAND_FILL
		_dates[i] = tab
	var spread := HBoxContainer.new()
	spread.size_flags_vertical = SIZE_EXPAND_FILL
	spread.add_theme_constant_override("separation", 22)
	add_child(spread)
	var left := UiHelpers.column(spread, 12)
	_picture = TextureRect.new()
	_picture.name = "YearPicture"
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_picture.size_flags_vertical = SIZE_EXPAND_FILL
	left.add_child(_picture)
	_caption = UiHelpers.label(left, "", 18)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var panel := UiHelpers.panel(spread)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = true
	UiHelpers.keyboard_scroll(_scroll)
	panel.add_child(_scroll)
	_page = UiHelpers.column(_scroll, 12)
	_page.size_flags_vertical = SIZE_EXPAND_FILL
	_page.alignment = ALIGNMENT_CENTER
	if selection in YearEvents.IDS[world]:
		_turn(YearEvents.IDS[world].find(selection))
	else:
		_choose(world)


func _choose(id: String) -> void:
	world = id
	for i in 4:
		if state.data.worlds[world].day <= YearEvents.DAYS[world][i] + YearEvents.SPAN - 1:
			_turn(i)
			return
	_turn(3)


func _turn(index: int) -> void:
	for child in _page.get_children():
		_page.remove_child(child)
		child.queue_free()
	_scroll.scroll_vertical = 0
	for key in _tabs:
		UiHelpers.style_small_button(_tabs[key], key != world)
	var complete := 0
	for i in 4:
		var event_id: String = YearEvents.IDS[world][i]
		var first: int = YearEvents.DAYS[world][i]
		var last := YearEvents.last_day(world, event_id)
		var status := YearEvents.status(state, world, event_id)
		var stamp := "Tag %d–%d" % [first, last]
		if status == "done":
			complete += 1
			stamp = "Geholfen"
		elif status in ["start", "finish", "waiting"]:
			stamp = "Bis Tag %d" % last
		_dates[i].text = SHORT[world][i] + "\n" + stamp
		UiHelpers.style_small_button(_dates[i], i != index)
	selection = YearEvents.IDS[world][index]
	var story: Dictionary = YearEvents.EVENTS[selection]
	var entry: Dictionary = state.data.year[world].get(selection, {})
	var stage := YearEvents.status(state, world, selection)
	var day: int = state.data.worlds[world].day
	var due := YearEvents.last_day(world, selection)
	var accent := MarketCalendar.PURPLE if world == "fantasy" else MarketCalendar.GREEN
	_picture.texture = load(YearEvents.image_path(world, index))
	_caption.text = "%s   ·   Heute ist Tag %d   ·   %d von 4 Projekten vollendet" % [UiHelpers.WORLD_NAMES[world], day, complete]
	_caption.add_theme_color_override("font_color", accent)
	UiHelpers.label(_page, "%s    /    Tag %d–%d" % [Seasons.name_for(due), YearEvents.DAYS[world][index], due], 18, true)
	UiHelpers.label(_page, story.title, 28).add_theme_color_override("font_color", accent)
	var earlier := YearEvents.echo(state, world, index)
	if not earlier.is_empty() and stage != "upcoming":
		UiHelpers.label(_page, earlier, 18, true)
	if stage not in ["finish", "waiting"]:
		UiHelpers.label(_page, story.intro, 20)
	else:
		UiHelpers.label(_page, "%s   ·   %s" % [YearEvents.partner(world, entry), story.paths[entry.path].caption], 20)
	_page.add_child(HSeparator.new())
	if stage == "done":
		var path: Dictionary = story.paths[entry.path]
		UiHelpers.label(_page, "%s mit %s   ·   Tag %d" % [path.caption, YearEvents.partner(world, entry), entry.finish], 19, true)
		UiHelpers.label(_page, YearEvents.outcome(selection, entry), 20)
		if index == 3:
			UiHelpers.label(_page, path.later, 18, true)
	elif stage in ["missed", "late"]:
		var message := "Diese Woche ist vorbei." if stage == "missed" else "Für den zweiten Besuch bleibt kein Tag mehr."
		if not entry.is_empty():
			message += " Das Projekt mit %s blieb unvollendet." % YearEvents.partner(world, entry)
		if world == "real" and not state.data.journal.pages.has(ArchiveStory.PAGES[index]):
			message += " Ab Tag %d findest du die Unterlagen bei einem Besuch in der Rathausmappe." % (due + 1)
		UiHelpers.label(_page, message, 19, true)
	elif stage == "waiting":
		UiHelpers.label(_page, YearEvents.outcome(selection, entry), 20)
		UiHelpers.label(_page, "Zugesagt! Komm ab morgen bis einschließlich Tag %d wieder. Du findest das Projekt bei jedem Besuch unter „Stadtgeschehen“." % due, 19, true)
	elif stage == "upcoming" or visiting != world:
		var hint := "Wähle bei einem Besuch in dieser Welt bis Tag %d ein Projekt. Hilf an einem späteren Tag bis Tag %d persönlich oder mit 1 × %s. Dein Laden kann dabei geöffnet bleiben." % [due - 1, due, GameCatalog.name_for(story.material)]
		if not entry.is_empty():
			hint = "Besuche bis Tag %d einen Ort in dieser Welt, um %s zu helfen." % [due, YearEvents.partner(world, entry)]
		UiHelpers.label(_page, hint, 19, true)
	elif stage == "start":
		UiHelpers.label(_page, "Wähle dein Projekt. Ab morgen kannst du bis Tag %d persönlich helfen oder 1 × %s spenden." % [due, GameCatalog.name_for(story.material)], 18, true)
		for i in 2:
			var partner := YearEvents.partner(world, {"path": i})
			_action("%s   ·   %s" % [partner, story.paths[i].caption], "YearStart_%d" % i, "start_highlight", i)
	elif stage == "finish":
		var path: Dictionary = story.paths[entry.path]
		var stock: int = state.data.inventory.materials.get(story.material, 0)
		UiHelpers.label(_page, path.task, 20)
		var relation: int = state.data.worlds[world].rivals.relations[entry.path]
		var tip := "Persönliche Hilfe verbessert eure Beziehung um eine Stufe, eine Spende um zwei."
		if relation == 2:
			tip = "Eure Beziehung ist schon herzlich. Wähle, wie eure Geschichte weitergeht."
		elif relation == 1:
			tip = "Ihr seid euch schon freundlich gesinnt. Beide Wege führen zur besten Beziehung."
		UiHelpers.label(_page, tip, 18, true)
		_action(path.action + "   ·   Persönlich helfen", "YearWork", "finish_highlight", "work")
		_action("%s   ·   1 × %s (%d im Lager)" % [path.give, GameCatalog.name_for(story.material), stock], "YearGift", "finish_highlight", "gift").disabled = stock < 1


func _action(caption: String, key: String, action: String, option: Variant) -> Button:
	var button := UiHelpers.small_button(_page, caption, key, command_requested.emit.bind(action, [selection, option]), false)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.custom_minimum_size.y = 46
	return button
