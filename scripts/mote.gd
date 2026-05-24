extends Sprite2D

@export var wake_padding: float = 16.0

var _awakened := false

func _ready() -> void:
	var manager := get_tree().get_first_node_in_group("restoration")
	if manager:
		manager.restoration_painted.connect(_on_restoration_painted)

func _on_restoration_painted(world_pos: Vector2, world_radius: float) -> void:
	if _awakened:
		return
	if global_position.distance_to(world_pos) < world_radius + wake_padding:
		_awakened = true
		_wake()

func _wake() -> void:
	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "scale", scale * 3.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, 0.7)
	tween.tween_property(self, "rotation", PI * 1.5, 0.7)
	tween.chain().tween_callback(queue_free)
