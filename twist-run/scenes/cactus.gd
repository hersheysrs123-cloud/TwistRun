extends CharacterBody2D

const SPEED = 500.0
@onready var sprite = $AnimatedSprite2D
@onready var hitbox = $CollisionShape2D
@onready var area2d = $Area2D/area2dHitbox
@onready var main = get_parent()

func _ready() -> void:
	get_tree().paused = false
	
func _physics_process(_delta: float) -> void:
	if main.switched == false:
		velocity.x = -SPEED * (main.rate)
	else:
		velocity.x = SPEED * (main.rate)
	move_and_slide()
	
