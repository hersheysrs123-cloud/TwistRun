extends CharacterBody2D

const SPEED = 600.0
# Arrow Collision DEV Toggle
@onready var test_switch: bool = true
@onready var sprite = $Sprite2D
@onready var hitbox = $Area2D/CollisionShape2D
@onready var main = get_parent()

func _ready() -> void:
	get_tree().paused = false
	if test_switch:
		hitbox.set_deferred("disabled", "true")
	
func _physics_process(_delta: float) -> void:
	if main.switched == false:
		velocity.x = -SPEED * (main.rate_S)
	else:
		velocity.x = SPEED * (main.rate_S)
	move_and_slide()
	
