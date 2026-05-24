extends Node2D

@onready var post_process: ColorRect = $DormancyLayer/PostProcess
@onready var hint: Label = $UI/HintLabel
@onready var ground: TileMapLayer = $World/Ground

const ASLEEP_HINT := "The garden sleeps. Move with WASD. Press SPACE to wake it."
const AWAKE_HINT := "The garden remembers. Move with WASD. Press SPACE to let it rest."

const SOURCE_ID := 0
const GRASS_ATLAS := Vector2i(0, 0)
const STONE_ATLAS := Vector2i(1, 0)

const ROOM_COLS := 20
const ROOM_ROWS := 12

var is_asleep := true
var tween: Tween

func _ready() -> void:
	_set_sleep_instant(1.0)
	_paint_test_room()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		toggle_sleep()

func toggle_sleep() -> void:
	is_asleep = not is_asleep
	var target := 1.0 if is_asleep else 0.0
	_tween_sleep(target, 1.8)
	hint.text = ASLEEP_HINT if is_asleep else AWAKE_HINT

func _tween_sleep(target: float, duration: float) -> void:
	var mat: ShaderMaterial = post_process.material
	if tween:
		tween.kill()
	tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.tween_method(
		func(v): mat.set_shader_parameter("sleep_amount", v),
		float(mat.get_shader_parameter("sleep_amount")),
		target,
		duration,
	)

func _set_sleep_instant(value: float) -> void:
	var mat: ShaderMaterial = post_process.material
	mat.set_shader_parameter("sleep_amount", value)

func _paint_test_room() -> void:
	for x in ROOM_COLS:
		for y in ROOM_ROWS:
			var is_border := x == 0 or x == ROOM_COLS - 1 or y == 0 or y == ROOM_ROWS - 1
			var atlas := STONE_ATLAS if is_border else GRASS_ATLAS
			ground.set_cell(Vector2i(x, y), SOURCE_ID, atlas)

	for cell in [
		Vector2i(5, 3), Vector2i(5, 4),
		Vector2i(14, 7), Vector2i(14, 8),
		Vector2i(10, 9),
	]:
		ground.set_cell(cell, SOURCE_ID, STONE_ATLAS)
