extends Node2D

@onready var dormancy: ColorRect = $World/Dormancy
@onready var voice_label: Label = $UI/VoiceLabel
@onready var ground: TileMapLayer = $World/Ground
@onready var player: CharacterBody2D = $World/Player
@onready var motes_root: Node2D = $World/Motes
@onready var sleepers_root: Node2D = $World/Sleepers
@onready var manager: RestorationManager = $RestorationManager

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

const MOTE_COUNT := 45
const MOTE_SCENE := preload("res://scenes/mote.tscn")

const SLEEPER_SCENE := preload("res://scenes/sleeper.tscn")
const SLEEPER_POSITIONS := [
	Vector2(1200, 400),
	Vector2(500, 800),
	Vector2(1500, 750),
]

const VOICE_FIRST_RESTORE := "…oh. you came back."
const VOICE_FIRST_WAKE := "…not that one."

var _sleeper_voice_played := false
var _voice_tween: Tween

func _ready() -> void:
	manager.world_size = Vector2(ROOM_COLS * TILE_SIZE, ROOM_ROWS * TILE_SIZE)
	var mat: ShaderMaterial = dormancy.material
	mat.set_shader_parameter("restoration_mask", manager.mask_texture)

	_paint_test_room()
	_spawn_motes()
	_spawn_sleepers()
	_setup_camera_limits()

	manager.first_restoration.connect(_on_first_restoration)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		manager.reset()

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

func _spawn_motes() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var placed := 0
	var attempts := 0
	while placed < MOTE_COUNT and attempts < 1000:
		attempts += 1
		var cx := rng.randi_range(1, ROOM_COLS - 2)
		var cy := rng.randi_range(1, ROOM_ROWS - 2)
		var cell := Vector2i(cx, cy)
		if cell in INTERIOR_OBSTACLES:
			continue
		var mote: Sprite2D = MOTE_SCENE.instantiate()
		mote.position = Vector2(
			cx * TILE_SIZE + rng.randi_range(10, TILE_SIZE - 10),
			cy * TILE_SIZE + rng.randi_range(10, TILE_SIZE - 10),
		)
		motes_root.add_child(mote)
		placed += 1

func _spawn_sleepers() -> void:
	for pos in SLEEPER_POSITIONS:
		var sleeper: Sprite2D = SLEEPER_SCENE.instantiate()
		sleeper.position = pos
		sleeper.woke_up.connect(_on_sleeper_woken)
		sleepers_root.add_child(sleeper)

func _setup_camera_limits() -> void:
	var cam: Camera2D = player.get_node("Camera")
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = ROOM_COLS * TILE_SIZE
	cam.limit_bottom = ROOM_ROWS * TILE_SIZE

func _on_first_restoration() -> void:
	_show_voice(VOICE_FIRST_RESTORE)

func _on_sleeper_woken() -> void:
	if _sleeper_voice_played:
		return
	_sleeper_voice_played = true
	_show_voice(VOICE_FIRST_WAKE)

func _show_voice(text: String, hold_duration: float = 2.5) -> void:
	if _voice_tween:
		_voice_tween.kill()
	voice_label.text = text
	voice_label.modulate.a = 0.0
	_voice_tween = create_tween()
	_voice_tween.tween_property(voice_label, "modulate:a", 1.0, 1.5)
	_voice_tween.tween_interval(hold_duration)
	_voice_tween.tween_property(voice_label, "modulate:a", 0.0, 1.5)
