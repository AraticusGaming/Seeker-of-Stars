extends Node
## Headless smoke test for the core systems.
## Run from the project folder:
##   godot --headless --path . res://tests/core_test.tscn
## Exit code 0 = all checks passed.

var _checks := 0
var _failures := 0
var _signals: Dictionary = {}


func _ready() -> void:
	SaveManager.autosave_enabled = false
	EventDirector.nightly_chance = 0.0
	EventBus.game_over.connect(func(_r): _signals["game_over"] = true)
	EventBus.star_impact.connect(func(): _signals["star_impact"] = true)
	EventBus.all_crew_down.connect(func(): _signals["all_crew_down"] = true)
	EventBus.story_beat_triggered.connect(func(b): _signals["beat"] = b.id)

	_test_data_loaded()
	_test_clock()
	_test_power()
	_test_meals()
	_test_starvation()
	await _test_blackouts()
	_test_story_beat()
	_test_events()
	_test_star_clock()
	_test_save_load()

	print("\n%d checks, %d failed" % [_checks, _failures])
	get_tree().quit(1 if _failures > 0 else 0)


func check(condition: bool, label: String) -> void:
	_checks += 1
	if condition:
		print("  PASS  ", label)
	else:
		_failures += 1
		print("  FAIL  ", label)


func _fresh() -> void:
	GameState.new_game(12345)
	_signals.clear()
	Clock.running = false
	Clock.is_sleeping = false


func _test_data_loaded() -> void:
	print("Data")
	check(PowerGrid.defs.size() == 11, "11 subsystems loaded (got %d)" % PowerGrid.defs.size())
	check(EventDirector.events.size() == 4, "4 events loaded (got %d)" % EventDirector.events.size())
	check(Story.beats.size() == 1, "1 story beat loaded from a subfolder (got %d)" % Story.beats.size())


func _test_clock() -> void:
	print("Clock")
	_fresh()
	check(Clock.time_string() == "Day 1, 06:00", "starts Day 1, 06:00")
	Clock.advance_hours(3)
	check(Clock.time_string() == "Day 1, 09:00", "advance 3 hours")
	Clock.advance_minutes(16 * 60)
	check(Clock.time_string() == "Day 2, 01:00", "rolls over midnight")
	check(GameState.star_days_remaining == 729, "star clock ticks down each day")
	Clock.sleep_until_morning()
	check(Clock.time_string() == "Day 2, 06:00", "sleep after midnight wakes same day")
	Clock.advance_hours(16)
	Clock.sleep_until_morning()
	check(Clock.time_string() == "Day 3, 06:00", "sleep at night wakes next morning")


func _test_power() -> void:
	print("Power")
	_fresh()
	check(PowerGrid.set_powered("life_support", true), "life support on (3 of 6)")
	check(not PowerGrid.set_powered("thrusters", true), "thrusters refused (need 4, have 3)")
	check(PowerGrid.available() == 3, "3 units spare")
	Clock.advance_hours(2)
	check(is_equal_approx(PowerGrid.reserve(), 46.0), "spare capacity charges reserve (+3/hr)")
	check(not PowerGrid.spend_reserve(1000), "can't overspend reserve")
	PowerGrid.set_powered("lighting", true)
	PowerGrid.change_capacity(-3)
	check(PowerGrid.is_powered("life_support") and not PowerGrid.is_powered("lighting"),
		"capacity loss sheds lowest priority first")


func _test_meals() -> void:
	print("Meals")
	_fresh()
	PowerGrid.set_powered("life_support", true)
	Clock.advance_days(1)
	check(Supplies.get_amount("food") == 8 and Supplies.get_amount("water") == 8,
		"two meals a day for two kids (food %d, water %d)" % [Supplies.get_amount("food"), Supplies.get_amount("water")])
	check(Crew.get_vital("troy", "health") == 100.0, "fed kids stay healthy")


func _test_starvation() -> void:
	print("Starvation")
	_fresh()
	PowerGrid.set_powered("life_support", true)
	GameState.supplies["food"] = 0
	GameState.supplies["water"] = 0
	Clock.advance_days(5)
	check(not Crew.is_alive("troy") and not Crew.is_alive("allie"), "no water for 5 days is fatal")
	check(_signals.has("game_over"), "game over fires when both die")


func _test_blackouts() -> void:
	print("Blackouts")
	_fresh()
	PowerGrid.set_powered("life_support", true)
	Crew.blackout("troy", 3, "concussion")
	check(Crew.active() == "allie", "control switches to Allie")
	check(not Crew.set_active("troy"), "can't switch to an unconscious kid")
	Clock.advance_to(4, Clock.WAKE_HOUR)
	check(Crew.is_conscious("troy"), "Troy wakes on day 4")

	_fresh()
	PowerGrid.set_powered("life_support", true)
	Crew.blackout("troy", 5, "concussion")
	Crew.blackout("allie", 2, "smoke")
	check(_signals.has("all_crew_down"), "both down is detected")
	await get_tree().process_frame
	check(GameState.day == 3 and Crew.is_conscious("allie"), "time skips until Allie wakes (day %d)" % GameState.day)
	check(Crew.active() == "allie", "the waking kid takes control")
	check(Supplies.get_amount("food") == 12, "nobody fed while both were out")


func _test_story_beat() -> void:
	print("Story")
	_fresh()
	GameState.set_flag("opening.blast_door_closed")
	check(_signals.get("beat") == "opening_blast_door", "blast door beat fires on its flag")
	check(is_equal_approx(PowerGrid.reserve(), 5.0), "blast door drains the reserve (40 -> 5)")
	check(GameState.get_flag("opening.locked_out"), "beat sets its own flags")
	_signals.erase("beat")
	GameState.set_flag("opening.blast_door_closed", false)
	GameState.set_flag("opening.blast_door_closed", true)
	check(not _signals.has("beat"), "once-only beat doesn't fire again")


func _test_events() -> void:
	print("Events")
	_fresh()
	EventDirector.fire_by_id("supply_cache")
	check(Supplies.get_amount("scrap") == 16, "supply cache adds scrap")
	var picks := {}
	for i in 50:
		var e := EventDirector.pick_event()
		if e:
			picks[e.id] = true
	check(not picks.has("supply_cache"), "cooldown keeps a fired event out of the pool")
	check(not picks.has("ceiling_collapse"), "min_day keeps late events out on day 1")
	GameState.day = 40
	EventDirector.fire_by_id("ceiling_collapse")
	var down := 0
	for id in GameState.CHARACTER_IDS:
		if not Crew.is_conscious(id):
			down += 1
	check(down == 1, "ceiling collapse knocks out one kid")


func _test_star_clock() -> void:
	print("Star clock")
	_fresh()
	Clock.modify_star_clock(10, "thruster burn")
	check(GameState.star_days_remaining == 740, "a burn buys days")
	GameState.star_days_remaining = 1
	Clock.advance_days(1)
	check(_signals.has("star_impact") and _signals.has("game_over"), "reaching zero ends the game")


func _test_save_load() -> void:
	print("Save / load")
	_fresh()
	Clock.advance_hours(30)
	GameState.set_flag("test.flag", 7)
	Supplies.add("scrap", 3)
	GameState.get_section("hab_deck_a")["data"]["door_1"] = "forced"
	var snapshot := GameState.to_dict()
	check(SaveManager.save_game(9) == OK, "save to slot 9")
	var expected_next := GameState.rng.randi()
	GameState.new_game(999)
	check(SaveManager.load_game(9) == OK, "load slot 9")
	check(GameState.day == snapshot["day"] and GameState.minute_of_day == snapshot["minute_of_day"], "time restored")
	check(GameState.get_flag("test.flag") == 7, "flags restored")
	check(Supplies.get_amount("scrap") == 13, "supplies restored")
	check(GameState.get_section("hab_deck_a")["data"]["door_1"] == "forced", "section state restored")
	check(GameState.rng.randi() == expected_next, "random state restored (no save-scumming rolls)")
	SaveManager.delete_save(9)
	check(not SaveManager.has_save(9), "delete save")
