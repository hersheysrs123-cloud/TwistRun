extends CharacterBody2D

const SPEED = 500.0
@onready var sprite = $AnimatedSprite2D
@onready var hitbox = $CollisionShape2D
@onready var area2d = $Area2D/area2dHitbox
@onready var main = get_parent()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print(hitbox.shape.size)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	velocity.x = -SPEED * (main.rate)
	move_and_slide()
	

		


func _on_area_2d_body_entered(_body: Node2D) -> void:
	get_tree().paused = true
