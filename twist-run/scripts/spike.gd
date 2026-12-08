extends CharacterBody2D

const SPEED = 500.0
# Spike Collision DEV Toggle
@onready var test_switch: bool = true
@onready var sprite = $AnimatedSprite2D
@onready var hitbox = $Area2D/CollisionShape2D
@onready var main = get_parent()

func _ready() -> void:
	get_tree().paused = false
	self.hide()
	if test_switch:
		hitbox.set_deferred("disabled", "true")
	
func _physics_process(_delta: float) -> void:
	if main.switched == false:
		velocity.x = -SPEED * (main.rate_S)
	else:
		velocity.x = SPEED * (main.rate_S)
	var distance = main.Player.global_position.distance_to(self.global_position)
	#print(distance, velocity.x)
	if distance / -velocity.x < 0.75 or distance / velocity.x > -0.75:
		sprite.play("pop")
		self.show()
	move_and_slide()
	
