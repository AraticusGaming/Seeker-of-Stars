extends Node
## Global signal hub.
##
## Systems never hold references to each other. To announce something, emit a signal
## here. To react to something, connect to it here. If two systems need to talk,
## the answer is a signal on the EventBus.

@warning_ignore_start("unused_signal")

# --- Time ---
signal time_changed(day: int, minute_of_day: int)
signal hour_passed(day: int, hour: int)
signal day_started(day: int)
signal day_ended(day: int)
signal sleep_started(day: int)
signal woke_up(day: int)

# --- Star clock ---
signal star_clock_changed(days_remaining: int, delta: int, reason: String)
signal star_impact

# --- Power ---
signal power_changed(capacity: int, used: int, reserve: float)
signal subsystem_toggled(subsystem_id: String, powered: bool)

# --- Supplies ---
signal supply_changed(supply_id: String, amount: int, delta: int)

# --- Crew ---
signal vital_changed(character_id: String, vital: String, value: float)
signal character_blacked_out(character_id: String, days: int, reason: String)
signal character_woke(character_id: String)
signal character_died(character_id: String, cause: String)
signal active_character_changed(character_id: String)
signal all_crew_down
signal game_over(reason: String)

# --- Story & events ---
signal flag_changed(flag: String, value: Variant)
signal story_beat_triggered(beat: StoryBeat)
signal game_event_triggered(event: GameEventDef)
signal journal_entry_added(day: int, text: String)

# --- World ---
signal section_entered(section_id: String)

# --- Saving ---
signal game_saved(slot: int)
signal game_loaded(slot: int)
