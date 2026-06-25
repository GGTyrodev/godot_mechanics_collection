class_name AdventurePlayableCharacter
extends CharacterBody2D

@export var walk_speed := 180.0
@export var run_speed := 360.0
@export var interaction_origin := Vector2(7, 102)
@export var interaction_reach := 48.0
@export var rotate_interaction_area := true

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interaction_area: Area2D = get_node_or_null("PlayerInteraction")

var last_direction := "s"
var facing_direction := Vector2.DOWN


func _physics_process(_delta: float) -> void:
	var input_direction := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)
	var is_running := Input.is_action_pressed("execute_action")
	var current_speed := run_speed if is_running else walk_speed

	if input_direction != Vector2.ZERO:
		facing_direction = input_direction.normalized()

	velocity = input_direction * current_speed
	move_and_slide()

	update_interaction_area()
	update_animation(input_direction, is_running)


func update_interaction_area() -> void:
	if interaction_area == null:
		return

	interaction_area.position = interaction_origin + facing_direction * interaction_reach

	if rotate_interaction_area:
		interaction_area.rotation = Vector2.DOWN.angle_to(facing_direction)


func update_animation(direction: Vector2, is_running: bool) -> void:
	if direction == Vector2.ZERO:
		animated_sprite.speed_scale = 1.0
		animated_sprite.play("idle")
		return

	animated_sprite.speed_scale = 1.5 if is_running else 1.0

	var direction_name := get_direction_name(direction)
	last_direction = direction_name
	animated_sprite.play("run_" + direction_name)


func get_direction_name(direction: Vector2) -> String:
	var x := roundi(direction.x)
	var y := roundi(direction.y)

	if x == 0 and y > 0:
		return "s"
	if x == 0 and y < 0:
		return "n"
	if x > 0 and y == 0:
		return "e"
	if x < 0 and y == 0:
		return "w"
	if x > 0 and y > 0:
		return "se"
	if x < 0 and y > 0:
		return "sw"
	if x > 0 and y < 0:
		return "ne"
	if x < 0 and y < 0:
		return "nw"

	return last_direction
