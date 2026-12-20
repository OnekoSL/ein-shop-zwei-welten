extends Control
signal new_requested
signal continue_requested
signal restore_requested
signal import_requested
signal export_requested
signal quit_requested
signal slot_requested(number: int)
signal difficulty_requested(level: String)
signal cancel_requested
var slot := 1
var slot_summaries: Array[String] = []
var focus_slot := false
var choosing_level := false
var can_continue := false
var ended_game := false
var can_restore := false
var save_status := ""

func _ready() -> void:
	%VersionLabel.text = "Prototyp %s" % ProjectSettings.get_setting("application/config/version")
	if choosing_level:
		_difficulty()
		return
	%SlotTitle.text = "Platz %d aktiv     ·     Tage in unserer Welt / Fantasywelt" % slot
	for index in slot_summaries.size():
		var number := index + 1
		var text := "Platz %d\n%s" % [number, slot_summaries[index]]
		var select := UiHelpers.small_button(%Slots, text, "SaveSlot_%d" % number, slot_requested.emit.bind(number), number != slot)
		select.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		select.custom_minimum_size.y = 96
		if number == slot and focus_slot:
			select.grab_focus.call_deferred()
	%ContinueButton.disabled = not can_continue
	%ContinueButton.text = "Spielende ansehen" if ended_game else "Fortsetzen"
	%ContinueButton.pressed.connect(func() -> void: continue_requested.emit())
	%StartButton.pressed.connect(func() -> void: new_requested.emit())
	%QuitButton.pressed.connect(func() -> void: quit_requested.emit())
	if OS.has_feature("web"):
		%QuitButton.text = "Zur Spieleübersicht"
		%VersionLabel.text = "Web-Beta %s" % ProjectSettings.get_setting("application/config/version")
	show_status(save_status)
	%RestoreButton.visible = can_restore
	UiHelpers.style_small_button(%RestoreButton, true)
	%RestoreButton.pressed.connect(func() -> void: restore_requested.emit())
	var footer := $Margin/Layout/Footer
	footer.add_theme_constant_override("separation", 14)
	var read := UiHelpers.small_button(footer, "Spielstand importieren", "ImportSave", import_requested.emit)
	var write := UiHelpers.small_button(footer, "Exportieren", "ExportSave", export_requested.emit)
	write.disabled = not can_continue
	footer.move_child(read, 1)
	footer.move_child(write, 2)
	footer.move_child(%RestoreButton, 0)
	if can_restore:
		footer.get_node("Worlds").text = ""
	for action in [read, write, %RestoreButton]:
		action.custom_minimum_size.y = 46
	if not focus_slot:
		UiHelpers.focus_first(self)

func show_status(text: String) -> void:
	%SaveStatus.text = text
	%SaveStatus.visible = not text.is_empty()


func _difficulty() -> void:
	$Margin/Layout/Eyebrow.text = "NEUES SPIEL   /   OMAS ERBE   /   PLATZ %d" % slot
	var hero := $Margin/Layout/Hero
	hero.get_node("Copy").hide()
	hero.get_node("Journey").hide()
	var body := UiHelpers.column(hero, 18)
	UiHelpers.label(body, "Wie hoch sind Omas Schulden?", 40)
	UiHelpers.label(body, "Du erbst zwei Tischlereien und ein gemeinsames Lager. In jeder Welt hast du 365 Tage Zeit.", 21, true)
	var cards := HBoxContainer.new()
	cards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(cards)
	var hints := {
		"easy": "Auch mit einfachen Küchenstühlen kannst du beide Läden retten.",
		"normal": "Lerne das Handwerk und verkaufe Möbel aus heimischen Rohstoffen.",
		"hard": "Um beide Läden zu retten, brauchst du auch Materialien aus der anderen Welt.",
		"impossible": "Jeder Tag zählt. Plane beide Läden gemeinsam und nutze jede Gelegenheit zum Handel."
	}
	for level in InheritanceRules.LEVELS:
		var amounts: Dictionary = InheritanceRules.LEVELS[level]
		var card := UiHelpers.panel(cards)
		UiHelpers.label(card, UiHelpers.debt(amounts, "real"), 29)
		UiHelpers.label(card, UiHelpers.debt(amounts, "fantasy"), 24)
		UiHelpers.label(card, hints[level], 19, true).size_flags_vertical = Control.SIZE_EXPAND_FILL
		var button := UiHelpers.button(card, InheritanceRules.NAMES[level], "Choose_" + level,
			func() -> void: difficulty_requested.emit(level), level != "normal")
		if level == "normal":
			button.grab_focus.call_deferred()
	UiHelpers.button(body, "Zurück", "CancelLevelButton", func() -> void: cancel_requested.emit(), true).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	$Margin/Layout/Footer/Worlds.text = "1 Goldmark = 100 Silbergroschen"
