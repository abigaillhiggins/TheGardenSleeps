extends CharacterBody2D

@export var speed: float = 220.0
@export var acceleration: float = 1800.0
@export var friction: float = 1600.0

@export var restore_radius: float = 130.0
@export var restore_strength: float = 0.85

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_dir != Vector2.ZERO:
		velocity = velocity.move_toward(input_dir * speed, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restore"):
		_emit_restoration()

func _emit_restoration() -> void:
	var manager: RestorationManager = get_tree().get_first_node_in_group("restoration")
	if manager:
		manager.paint(global_position, restore_radius, restore_strength)
