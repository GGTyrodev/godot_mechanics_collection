extends Sprite2D

var target_x := 64
var target_y := 64
var speed := 200
var is_moving := false

func _ready() -> void:
	modulate = Color(0.0, 0.552, 0.914, 1.0)
	centered = false
	position = Vector2(target_x, target_y)	
	
func is_walkable(target_pos: Vector2) -> bool:
	for tile in get_tree().get_nodes_in_group("tiles"):
		if tile.global_position == target_pos:
			return tile.walkable
	return true

func _process(delta: float) -> void:	
	if not is_moving:
		if Input.is_action_pressed("move_right"):
			var next_pos = Vector2(target_x + 64, target_y)
			if is_walkable(next_pos):
				is_moving = true
				target_x += 64
		elif Input.is_action_pressed("move_left"):
			var next_pos = Vector2(target_x - 64, target_y)
			if is_walkable(next_pos):
				is_moving = true
				target_x -= 64
		elif Input.is_action_pressed("move_down"):
			var next_pos = Vector2(target_x, target_y + 64)
			if is_walkable(next_pos):
				is_moving = true
				target_y += 64
		elif Input.is_action_pressed("move_up"):
			var next_pos = Vector2(target_x, target_y - 64)
			if is_walkable(next_pos):
				is_moving = true
				target_y -= 64
		
	position.x = move_toward(position.x, target_x, speed * delta)
	position.y = move_toward(position.y, target_y, speed * delta)
	if is_equal_approx(position.x, target_x) and is_equal_approx(position.y, target_y):
		is_moving = false
