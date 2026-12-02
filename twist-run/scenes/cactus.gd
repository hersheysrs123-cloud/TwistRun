extends CharacterBody2D

const SPEED = 400.0
@onready var main = get_parent()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	velocity.x = -SPEED * (main.rate)
	move_and_slide()
