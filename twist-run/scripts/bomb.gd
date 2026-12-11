extends Area2D

var speed: int = 200
var rot: int = 200
var rate: float = 1.0

@onready var main = get_parent()

func _ready() -> void:
	# Random Rotation
	rot = randi_range(1, 2)

func _process(delta: float) -> void:
	# Drops faster as time passes
	rate += 0.02
	position.y += speed * delta * rate
	if rot == 1:
		rotation += 4.5 * delta
	else:
		rotation += -4.5 * delta

func _on_body_entered(_body: Node2D) -> void:
	# ADD burst animation and AOE damage
	# Damage based on distance from player
	if self.global_position.distance_to(main.player.global_position) < 100:
		main.player_health -= 10
	elif self.global_position.distance_to(main.player.global_position) < 200:
		main.player_health -= 2
	self.queue_free()
