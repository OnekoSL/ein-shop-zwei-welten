extends SceneTree
## Run with the Godot console in headless mode and an isolated QA output folder.

var passed: Array[String] = []
var failed: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _check(condition: bool, label: String) -> void:
	(passed if condition else failed).append(label)
	if not condition:
		printerr("FAIL: " + label)


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		quit(1)
		return
	var directory := args[0].path_join("run-%d" % Time.get_ticks_usec())
	if DirAccess.make_dir_recursive_absolute(directory) != OK:
		quit(1)
		return
	var names: Array[String] = []
	var questions: Array[String] = []
	var greetings: Array[String] = []
	var regions: Array[Rect2] = []
	for world in ["real", "fantasy"]:
		for merchant in ["smith", "sawmill", "tailor"]:
			var state := GameState.new()
			var label := "%s %s / " % [world, merchant]
			var person := MerchantDialogue.name_for(world, merchant)
			var question := MerchantDialogue.topic(world, merchant)
			var greeting := MerchantDialogue.greeting(state, world, merchant)
			_check(not person.is_empty() and not names.has(person), label + "unique name")
			_check(question.ends_with("?") and not questions.has(question), label + "individual question")
			_check(not greeting.is_empty() and not greetings.has(greeting), label + "unique welcome")
			names.append(person)
			questions.append(question)
			greetings.append(greeting)
			_check_moods(state, world, merchant, label)
			var picture := MerchantPortrait.new()
			picture.world_id = world
			picture.merchant_id = merchant
			picture.state = state
			root.add_child(picture)
			await process_frame
			var texture := picture._portrait
			_check(picture.visible and texture != null and texture.atlas != null, label + "loaded portrait")
			if texture != null:
				var cell := texture.atlas.get_size() / Vector2(3, 2)
				var row := 0 if world == "real" else 1
				var column := ["smith", "sawmill", "tailor"].find(merchant)
				var bounds := Rect2(cell * Vector2(column, row), cell)
				_check(bounds.encloses(texture.region) and texture.region.has_area() and not regions.has(texture.region), label + "correct portrait crop")
				regions.append(texture.region)
			picture.free()
	var file := FileAccess.open(directory.path_join("report.json"), FileAccess.WRITE)
	if file == null:
		quit(1)
		return
	file.store_string(JSON.stringify({"passed": passed, "failed": failed}, "\t"))
	file.close()
	print("MERCHANT QA: %d passed, %d failed; %s" % [passed.size(), failed.size(), directory])
	quit(0 if failed.is_empty() else 1)


func _check_moods(state: GameState, world: String, merchant: String, label: String) -> void:
	var local: Dictionary = state.data.worlds[world]
	var material := GameCatalog.materials_for(world, merchant)[0]
	var other := "fantasy" if world == "real" else "real"
	var hidden := RegEx.create_from_string("[0-9%]|Chaos|Rufpunkte")
	state.data.worlds[other].reputation = 0
	local.chaos = 80
	var welcomes: Array[String] = []
	var replies: Array[String] = []
	for mood in [MerchantDialogue.Mood.FRIENDLY, MerchantDialogue.Mood.GUARDED, MerchantDialogue.Mood.COLD]:
		local.reputation = ReputationRules.INITIAL_REPUTATION - mood
		if mood > 0:
			local.dumping_materials[material] = mood
		var before := state.data.duplicate(true)
		var hello := MerchantDialogue.greeting(state, world, merchant)
		var answer := MerchantDialogue.reply(state, world, merchant)
		var text := hello + answer + MerchantDialogue.topic(world, merchant) + " ".join(MerchantDialogue.lines(state, world, merchant))
		var context := label + str(mood) + " / "
		_check(MerchantDialogue.mood_for(state, world, merchant) == mood, context + "local mood independent of world unrest and other world")
		_check(not welcomes.has(hello) and not hello.is_empty(), context + "mood-specific greeting")
		_check(not replies.has(answer) and not answer.is_empty(), context + "mood-specific reply")
		_check(text.contains("trauen sich kaum") and hidden.search(text) == null, context + "indirect hints")
		_check(state.data == before, context + "dialogue changes nothing")
		welcomes.append(hello)
		replies.append(answer)
	local.dumping_materials.clear()
	_check(MerchantDialogue.mood_for(state, world, merchant) == MerchantDialogue.Mood.GUARDED, label + "no personal surcharge")
	local.reputation -= 1
	_check(MerchantDialogue.mood_for(state, world, merchant) == MerchantDialogue.Mood.COLD, label + "cold from reputation alone")
