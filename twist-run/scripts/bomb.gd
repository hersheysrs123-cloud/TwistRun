extends Area2D

var speed: int = 200
var rot: int = 200
var rate: float = 1.0
@onready var main = get_parent()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	rot = randi_range(1, 2)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	rate += 0.02
	position.y += speed * delta * rate
	if rot == 1:
		rotation += 4.5 * delta
	else:
		rotation += -4.5 * delta


func _on_body_entered(_body: Node2D) -> void:
	# ADD burst animation and AOE damage
	if self.global_position.distance_to(main.player.global_position) < 100:
		main.player_health -= 10
	elif self.global_position.distance_to(main.player.global_position) < 200:
		main.player_health -= 2
	#print(main.player_health)
	self.queue_free()
