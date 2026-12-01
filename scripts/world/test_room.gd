extends ShipSection
## A placeholder room for testing movement, built from a text map.
## Edit ROOM_MAP to reshape it:  # = wall   . = floor   T / A = Troy / Allie start
## One character = one 16x16 tile.

const TILE := 16
const CREW_SCENE := preload("res://scenes/actors/crew_member.tscn")
const ROOM_MAP := [
	"##############################",
	"#............#...............#",
	"#............#...............#",
	"#....T.A.....#.......##......#",
	"#............#.......##......#",
	"#............................#",
	"#............................#",
	"#######..#########..##########",
	"#..............#.............#",
	"#..............#.............#",
	"#.....###......#.....#.......#",
	"#.....###....................#",
	"#............................#",
	"##############################",
]
const FLOOR_COLOR := Color("1c2230")
const FLOOR_LINE_COLOR := Color("232a3a")
const WALL_COLOR := Color("5b6270")

var _walls: Array[Rect2] = []


func _ready() -> void:
	section_id = "test_room"
	y_sort_enabled = true
	_build()
	super._ready()
	Clock.start()


## Test-room only: F2 swaps kids so both can be tried out.
## The real game has no free swap; story beats and split objectives call Crew.set_active().
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_swap"):
		Crew.switch_character()


func _build() -> void:
	var body := StaticBody2D.new()
	body.name = "Walls"
	add_child(body)
	for row in ROOM_MAP.size():
		var line: String = ROOM_MAP[row]
		for col in line.length():
			var cell := line[col]
			var top_left := Vector2(col * TILE, row * TILE)
			match cell:
				"#":
					var rect := Rect2(top_left, Vector2(TILE, TILE))
					_walls.append(rect)
					var shape := CollisionShape2D.new()
					var box := RectangleShape2D.new()
					box.size = rect.size
					shape.shape = box
					shape.position = rect.get_center()
					body.add_child(shape)
				"T":
					_spawn("troy", Color("4a7bd1"), top_left)
				"A":
					_spawn("allie", Color("d1594a"), top_left)


func _spawn(id: String, color: Color, top_left: Vector2) -> void:
	var member: CrewMember = CREW_SCENE.instantiate()
	member.name = id.capitalize()
	member.character_id = id
	member.placeholder_color = color
	member.position = top_left + Vector2(TILE / 2.0, TILE)
	add_child(member)


func _draw() -> void:
	var size := Vector2(ROOM_MAP[0].length(), ROOM_MAP.size()) * TILE
	draw_rect(Rect2(Vector2.ZERO, size), FLOOR_COLOR)
	for x in range(0, int(size.x) + 1, TILE):
		draw_line(Vector2(x, 0), Vector2(x, size.y), FLOOR_LINE_COLOR)
	for y in range(0, int(size.y) + 1, TILE):
		draw_line(Vector2(0, y), Vector2(size.x, y), FLOOR_LINE_COLOR)
	for rect in _walls:
		draw_rect(rect, WALL_COLOR)
		draw_rect(rect, WALL_COLOR.darkened(0.4), false, 1.0)
