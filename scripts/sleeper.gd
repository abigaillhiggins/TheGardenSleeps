extends Sprite2D

signal woke_up

enum State { DORMANT, STIRRING, AWAKENED }

@export var stir_threshold: int = 3
@export var move_speed: float = 55.0
@export var unpaint_radius: float = 95.0
@export var unpaint_interval: float = 0.45
@export var unpaint_strength: float = 0.5
@export var wake_distance_padding: float = 8.0

var state: State = State.DORMANT
var stir_count: int = 0
var move_direction: Vector2 = Vector2.ZERO

var _base_scale: Vector2
var _manager: RestorationManager
var _breath_tween: Tween
var _stir_tween: Tween
var _unpaint_timer: float = 0.0
var _world_size: Vector2 = Vector2(1920, 1152)

func _ready() -> void:
	set_process(false)
	_base_scale = scale
	_manager = get_tree().get_first_node_in_group("restoration")
	if _manager:
		_manager.restoration_painted.connect(_on_restoration_painted)
		_world_size = _manager.world_size
	_start_breathing()

func _process(delta: float) -> void:
	if state != State.AWAKENED:
		return

	global_position += move_direction * move_speed * delta

	var margin := 48.0
	if global_position.x < margin and move_direction.x < 0:
		move_direction.x = -move_direction.x
	elif global_position.x > _world_size.x - margin and move_direction.x > 0:
		move_direction.x = -move_direction.x
	if global_position.y < margin and move_direction.y < 0:
		move_direction.y = -move_direction.y
	elif global_position.y > _world_size.y - margin and move_direction.y > 0:
		move_direction.y = -move_direction.y

	_unpaint_timer += delta
	if _unpaint_timer >= unpaint_interval:
		_unpaint_timer = 0.0
		if _manager:
			_manager.unpaint(global_position, unpaint_radius, unpaint_strength)

func _on_restoration_painted(world_pos: Vector2, world_radius: float) -> void:
	if state == State.AWAKENED:
		return
	if global_position.distance_to(world_pos) < world_radius + wake_distance_padding:
		_stir()

func _stir() -> void:
	stir_count += 1
	state = State.STIRRING

	if _breath_tween:
		_breath_tween.kill()
	if _stir_tween:
		_stir_tween.kill()

	_stir_tween = create_tween()
	_stir_tween.tween_property(self, "modulate", Color(1.6, 1.3, 1.1, 1), 0.15)
	_stir_tween.parallel().tween_property(self, "scale", _base_scale * 1.3, 0.15)
	_stir_tween.tween_property(self, "modulate", Color(1, 1, 1, 1), 0.4)
	_stir_tween.parallel().tween_property(self, "scale", _base_scale, 0.4)

	if stir_count >= stir_threshold:
		_wake()
	else:
		_stir_tween.tween_callback(_start_breathing)

func _wake() -> void:
	state = State.AWAKENED
	if _breath_tween:
		_breath_tween.kill()
	if _stir_tween:
		_stir_tween.kill()

	move_direction = Vector2.from_angle(randf() * TAU)

	var awake_tween := create_tween().set_parallel(true)
	awake_tween.tween_property(self, "scale", _base_scale * 1.8, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	awake_tween.tween_property(self, "modulate", Color(0.6, 0.55, 0.75, 1), 0.7)

	set_process(true)
	woke_up.emit()

func _start_breathing() -> void:
	if _breath_tween:
		_breath_tween.kill()
	_breath_tween = create_tween().set_loops()
	_breath_tween.tween_property(self, "scale", _base_scale * 1.12, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_breath_tween.tween_property(self, "scale", _base_scale, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
