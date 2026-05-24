extends Node2D

@onready var post_process: ColorRect = $DormancyLayer/PostProcess
@onready var hint: Label = $UI/HintLabel
@onready var ground: TileMapLayer = $World/Ground
@onready var player: CharacterBody2D = $World/Player

const AWAKE_HINT := "Move with WASD. Press SPACE to let the garden sleep."
const ASLEEP_HINT := "The garden sleeps. Press SPACE to wake it."

const SOURCE_ID := 0
const GRASS_ATLASES := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)]
const STONE_ATLAS := Vector2i(3, 0)

const ROOM_COLS := 30
const ROOM_ROWS := 18
const TILE_SIZE := 64
const INTERIOR_OBSTACLES := [
	Vector2i(8, 5), Vector2i(8, 6),
	Vector2i(22, 11), Vector2i(22, 12),
	Vector2i(15, 14),
	Vector2i(15, 4),
	Vector2i(6, 12), Vector2i(7, 12),
	Vector2i(24, 4),
]

var is_asleep := false
var tween: Tween

func _ready() -> void:
	_set_sleep_instant(0.0)
	_paint_test_room()
	_setup_camera_limits()
	hint.text = AWAKE_HINT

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
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	for x in ROOM_COLS:
		for y in ROOM_ROWS:
			var is_border := x == 0 or x == ROOM_COLS - 1 or y == 0 or y == ROOM_ROWS - 1
			if is_border:
				ground.set_cell(Vector2i(x, y), SOURCE_ID, STONE_ATLAS)
			else:
				var roll := rng.randf()
				var variant: Vector2i
				if roll < 0.78:
					variant = GRASS_ATLASES[0]
				elif roll < 0.95:
					variant = GRASS_ATLASES[1]
				else:
					variant = GRASS_ATLASES[2]
				ground.set_cell(Vector2i(x, y), SOURCE_ID, variant)

	for cell in INTERIOR_OBSTACLES:
		ground.set_cell(cell, SOURCE_ID, STONE_ATLAS)

func _setup_camera_limits() -> void:
	var cam: Camera2D = player.get_node("Camera")
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = ROOM_COLS * TILE_SIZE
	cam.limit_bottom = ROOM_ROWS * TILE_SIZE
