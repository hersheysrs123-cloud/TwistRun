extends CharacterBody2D

@onready var main = get_parent()
const SPEED = 300.0
const JUMP_VELOCITY = -1000.0

func _ready() -> void:
	get_tree().paused = false
	

func _physics_process(delta: float) -> void:
	# Stop all movement.
	if !main.can_move and !main.can_jump:
		velocity = Vector2.ZERO
		move_and_slide()
		return
		
	# Gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_pressed("jump") and is_on_floor() and main.can_jump:
		velocity.y = JUMP_VELOCITY

	# Handle movement.
	var direction := Input.get_axis("left", "right")
	if direction and main.can_move:
		velocity.x = direction * SPEED
	elif main.can_move:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	move_and_slide()
