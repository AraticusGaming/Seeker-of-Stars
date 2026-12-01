extends CanvasLayer
## Placeholder HUD for testing: time, star clock, who you're controlling,
## their movement state and a stamina bar. Replaced by the real HUD later.

var _label: Label
var _stamina_bar: ProgressBar


func _ready() -> void:
	var panel := VBoxContainer.new()
	panel.position = Vector2(6, 4)
	add_child(panel)

	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 8)
	panel.add_child(_label)

	_stamina_bar = ProgressBar.new()
	_stamina_bar.custom_minimum_size = Vector2(80, 6)
	_stamina_bar.show_percentage = false
	_stamina_bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	panel.add_child(_stamina_bar)

	var help := Label.new()
	help.add_theme_font_size_override("font_size", 8)
	help.text = "WASD move | Shift sprint | Ctrl/C sneak | Space dodge | F2 debug swap"
	help.modulate = Color(1, 1, 1, 0.6)
	panel.add_child(help)


func _process(_delta: float) -> void:
	var member := _controlled()
	if member == null:
		return
	_label.text = "%s  |  %d days to impact\n%s  [%s]%s" % [
		Clock.time_string(),
		GameState.star_days_remaining,
		member.character_id.capitalize(),
		CrewMember.MoveState.keys()[member.move_state],
		"  WINDED" if member.is_winded else "",
	]
	_stamina_bar.max_value = member.effective_max_stamina()
	_stamina_bar.value = member.stamina


func _controlled() -> CrewMember:
	for node in get_tree().get_nodes_in_group("crew"):
		var member := node as CrewMember
		if member and member.is_controlled():
			return member
	return null
