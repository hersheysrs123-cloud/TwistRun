extends CharacterBody2D

const SPEED = 500.0
@onready var sprite = $AnimatedSprite2D
@onready var hitbox = $CollisionShape2D
@onready var main = get_parent()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(hitbox.shape.size)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	velocity.x = -SPEED * (main.rate)
	move_and_slide()
	
func hitboxswitch():
	if sprite.frame == 1:
		hitbox.position = Vector2(-0.5, 8.0)
		hitbox.shape.size = Vector2(9.0, 16.0)
	elif sprite.frame == 2:
		hitbox.position = Vector2(0.5, 6.5)
		hitbox.shape.size = Vector2(23.0, 19.0)
	elif sprite.frame == 3:
		hitbox.position = Vector2(-0.5, 8.0)
		hitbox.shape.size = Vector2(23.0, 16.0)
	elif sprite.frame == 4:
		hitbox.position = Vector2(0.0, 9.5)
		hitbox.shape.size = Vector2(16.0, 13.0)
	else:
		hitbox.position = Vector2(0.0, 5.5)
		hitbox.shape.size = Vector2(12.0, 21.0)
