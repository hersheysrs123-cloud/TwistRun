extends CharacterBody2D

const SPEED = 500.0
# Cactus Collision DEV Toggle
@onready var test_switch: bool = true
@onready var sprite = $AnimatedSprite2D
@onready var hitbox = $CollisionShape2D
@onready var area2d = $Area2D/area2dHitbox
@onready var main = get_parent()

func _ready() -> void:
	get_tree().paused = false
	if test_switch:
		area2d.set_deferred("disabled", "true")
	
func _physics_process(_delta: float) -> void:
	if main.switched == false:
		velocity.x = -SPEED * (main.rate_S)
	else:
		velocity.x = SPEED * (main.rate_S)
	move_and_slide()
	
