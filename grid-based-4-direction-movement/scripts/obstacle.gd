extends Sprite2D

var walkable := false

func _ready() -> void:
	centered = false
	add_to_group("tiles")
