extends CharacterBody2D

const SPEED = 600.0

@onready var sprite = $Sprite2D
@onready var hitbox = $Area2D/CollisionShape2D
@onready var main = get_parent()

func _ready() -> void:
	get_tree().paused = false
	if !main.obstacle_collisions:
		hitbox.set_deferred("disabled", "true")
	
func _physics_process(_delta: float) -> void:
	# Movement based on current direction
	if main.switched == false:
		velocity.x = -SPEED * (main.rate_S)
	else:
		velocity.x = SPEED * (main.rate_S)
	move_and_slide()
	
