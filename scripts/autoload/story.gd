extends Node
## Fires StoryBeats when their trigger happens and their conditions are met.
##
## Beats are data: one StoryBeat .tres per beat anywhere under res://data/story/.
## This system decides WHEN a beat happens. Showing it (dialogue, cutscene) is the
## presentation layer's job: it listens for EventBus.story_beat_triggered.

const BEATS_DIR := "res://data/story"

var beats: Array[StoryBeat] = []


func _ready() -> void:
	for res in DataLoader.load_all(BEATS_DIR):
		if res is StoryBeat:
			beats.append(res)
	EventBus.day_started.connect(func(_day: int): _check(StoryBeat.Trigger.DAY_STARTED))
	EventBus.flag_changed.connect(func(_flag: String, _value: Variant): _check(StoryBeat.Trigger.FLAG_CHANGED))
	EventBus.section_entered.connect(func(section_id: String): _check(StoryBeat.Trigger.SECTION_ENTERED, section_id))


## Fire a MANUAL beat from code (an interaction, a door, a cutscene).
## Returns false if the beat doesn't exist or its conditions aren't met.
func fire(beat_id: String) -> bool:
	for beat in beats:
		if beat.id == beat_id:
			if not beat.conditions_met():
				return false
			_fire(beat)
			return true
	push_warning("Story: no beat with id '%s'" % beat_id)
	return false


func _check(trigger: StoryBeat.Trigger, section_id: String = "") -> void:
	for beat in beats:
		if beat.trigger != trigger:
			continue
		if trigger == StoryBeat.Trigger.SECTION_ENTERED and beat.section_id != section_id:
			continue
		if beat.conditions_met():
			_fire(beat)


func _fire(beat: StoryBeat) -> void:
	# Mark first, so a flag set by this beat's own effects can't fire it again.
	GameState.mark_fired(beat.id)
	Effects.apply(beat.effects)
	if beat.journal_text != "":
		GameState.add_journal(beat.journal_text)
	EventBus.story_beat_triggered.emit(beat)
