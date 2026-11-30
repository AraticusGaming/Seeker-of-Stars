class_name Effects
extends RefCounted
## Applies an effects dictionary from a StoryBeat or GameEventDef.
##
## Supported keys (all optional):
##   "supplies":       {"scrap": 5, "food": -2}
##   "star_days":      -3                    (negative = closer to the star)
##   "power_reserve":  -35
##   "power_capacity": 2
##   "flags":          {"opening.locked_out": true}
##   "vitals":         {"troy": {"health": -20}, "all": {"morale": 10}}
##   "blackout":       {"character": "random", "days": 3, "reason": "Concussion"}
##                     ("days" can also be a [min, max] range)
##   "journal":        "Text added to today's journal."
##
## Character keys: "troy", "allie", "active", "all", or "random" (living characters only).


static func apply(effects: Dictionary) -> void:
	if effects.has("supplies"):
		var supplies: Dictionary = effects["supplies"]
		for supply_id in supplies:
			Supplies.add(supply_id, int(supplies[supply_id]))

	if effects.has("star_days"):
		Clock.modify_star_clock(int(effects["star_days"]), "event")

	if effects.has("power_reserve"):
		PowerGrid.add_reserve(float(effects["power_reserve"]))

	if effects.has("power_capacity"):
		PowerGrid.change_capacity(int(effects["power_capacity"]))

	if effects.has("vitals"):
		var vitals: Dictionary = effects["vitals"]
		for target in vitals:
			for character_id in _resolve(target):
				var changes: Dictionary = vitals[target]
				for vital in changes:
					Crew.change_vital(character_id, vital, float(changes[vital]))

	if effects.has("journal"):
		GameState.add_journal(effects["journal"])

	# Flags and blackouts last: flags can trigger more story beats, and a blackout
	# can jump time, so everything above should already be applied.
	if effects.has("flags"):
		var flags: Dictionary = effects["flags"]
		for flag in flags:
			GameState.set_flag(flag, flags[flag])

	if effects.has("blackout"):
		var b: Dictionary = effects["blackout"]
		var days: Variant = b.get("days", 1)
		var day_count := 1
		if days is Array and days.size() == 2:
			day_count = GameState.rng.randi_range(int(days[0]), int(days[1]))
		else:
			day_count = int(days)
		for character_id in _resolve(b.get("character", "random")):
			Crew.blackout(character_id, day_count, b.get("reason", "unknown"))


static func _resolve(target: String) -> Array[String]:
	var living: Array[String] = []
	for id in GameState.CHARACTER_IDS:
		if Crew.is_alive(id):
			living.append(id)
	match target:
		"all":
			return living
		"active":
			return [Crew.active()] if Crew.is_alive(Crew.active()) else []
		"random":
			if living.is_empty():
				return []
			return [living[GameState.rng.randi_range(0, living.size() - 1)]]
		_:
			return [target] if target in living else []
