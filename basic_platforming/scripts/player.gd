extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


const SPEED = 300.0
const JUMP_VELOCITY = -500.0


func _physics_process(delta: float) -> void:
	# ----- Gravity -----
	if not is_on_floor():
		velocity += get_gravity() * delta

	# ----- Handle Jump -----
	var is_falling = false
	if not is_on_floor():
		if velocity.y >= 0:
			change_animation("fall")
			is_falling = true
		else:
			change_animation("jump")
			is_falling = false
	
	if Input.is_action_just_pressed("execute_action") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	if Input.is_action_just_released("execute_action") and not is_falling:
		velocity.y = 0

	# ----- Movement -----
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = direction * SPEED
		if is_on_floor():
			change_animation("run")
			
		if direction < 0:
			$AnimatedSprite2D.flip_h = true
		elif direction > 0:
			$AnimatedSprite2D.flip_h = false
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		if is_on_floor():
			change_animation("idle")

	move_and_slide()
	
func change_animation(anim_name: String) -> void:
	var current_anim = animated_sprite.animation
	if anim_name != current_anim:
		animated_sprite.play(anim_name)
