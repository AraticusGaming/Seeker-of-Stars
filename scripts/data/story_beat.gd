class_name StoryBeat
extends TriggerDef
## A scripted story moment. When its trigger happens and its conditions are met,
## it applies its effects, writes to the journal, and can start a dialogue.

enum Trigger {
	DAY_STARTED,      ## Checked every new day.
	FLAG_CHANGED,     ## Checked whenever any flag changes.
	SECTION_ENTERED,  ## Checked when the player enters `section_id`.
	MANUAL,           ## Only fires from code: Story.fire("beat_id").
}

@export var trigger: Trigger = Trigger.FLAG_CHANGED
## For SECTION_ENTERED beats.
@export var section_id: String = ""

@export_group("Presentation")
## A Dialogue Manager file to play, e.g. "res://dialogue/act1/allie_wakes.dialogue".
@export_file("*.dialogue") var dialogue_file: String = ""
@export var dialogue_title: String = "start"
## Added to the journal / morning briefing.
@export_multiline var journal_text: String = ""
## Pause the clock while this beat's dialogue plays.
@export var pauses_clock: bool = true
