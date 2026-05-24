class_name RestorationManager
extends Node

signal restoration_painted(world_pos: Vector2, world_radius: float)
signal first_restoration

const MASK_WIDTH := 240
const MASK_HEIGHT := 144

@export var world_size: Vector2 = Vector2(1920, 1152)

var mask_image: Image
var mask_texture: ImageTexture
var _has_painted := false

func _ready() -> void:
	add_to_group("restoration")
	mask_image = Image.create(MASK_WIDTH, MASK_HEIGHT, false, Image.FORMAT_RGBA8)
	mask_image.fill(Color(0, 0, 0, 1))
	mask_texture = ImageTexture.create_from_image(mask_image)

func paint(world_pos: Vector2, world_radius: float, strength: float = 1.0) -> void:
	var center := world_pos * Vector2(MASK_WIDTH, MASK_HEIGHT) / world_size
	var radius_mask := world_radius * float(MASK_WIDTH) / world_size.x
	var pad := int(ceil(radius_mask)) + 1

	var min_x := maxi(0, int(center.x) - pad)
	var max_x := mini(MASK_WIDTH - 1, int(center.x) + pad)
	var min_y := maxi(0, int(center.y) - pad)
	var max_y := mini(MASK_HEIGHT - 1, int(center.y) + pad)

	for px in range(min_x, max_x + 1):
		for py in range(min_y, max_y + 1):
			var d := Vector2(px, py).distance_to(center)
			var t := clampf(1.0 - d / radius_mask, 0.0, 1.0)
			var contribution: float = strength * smoothstep(0.0, 1.0, t)
			var current := mask_image.get_pixel(px, py).r
			if contribution > current:
				mask_image.set_pixel(px, py, Color(contribution, 0, 0, 1))

	mask_texture.update(mask_image)

	if not _has_painted:
		_has_painted = true
		first_restoration.emit()
	restoration_painted.emit(world_pos, world_radius)

func unpaint(world_pos: Vector2, world_radius: float, strength: float = 1.0) -> void:
	var center := world_pos * Vector2(MASK_WIDTH, MASK_HEIGHT) / world_size
	var radius_mask := world_radius * float(MASK_WIDTH) / world_size.x
	var pad := int(ceil(radius_mask)) + 1

	var min_x := maxi(0, int(center.x) - pad)
	var max_x := mini(MASK_WIDTH - 1, int(center.x) + pad)
	var min_y := maxi(0, int(center.y) - pad)
	var max_y := mini(MASK_HEIGHT - 1, int(center.y) + pad)

	for px in range(min_x, max_x + 1):
		for py in range(min_y, max_y + 1):
			var d := Vector2(px, py).distance_to(center)
			var t := clampf(1.0 - d / radius_mask, 0.0, 1.0)
			var subtraction: float = strength * smoothstep(0.0, 1.0, t)
			var current := mask_image.get_pixel(px, py).r
			var new_value := maxf(0.0, current - subtraction)
			mask_image.set_pixel(px, py, Color(new_value, 0, 0, 1))

	mask_texture.update(mask_image)

func reset() -> void:
	mask_image.fill(Color(0, 0, 0, 1))
	mask_texture.update(mask_image)
