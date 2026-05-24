extends Node2D

@onready var post_process: ColorRect = $DormancyLayer/PostProcess
@onready var hint: Label = $UI/HintLabel

const ASLEEP_HINT := "The garden sleeps. Press SPACE to wake it."
const AWAKE_HINT := "The garden remembers. Press SPACE to let it rest."

var is_asleep := true
var tween: Tween

func _ready() -> void:
	_set_sleep_instant(1.0)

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
