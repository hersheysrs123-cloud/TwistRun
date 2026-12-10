extends Area2D

@onready var main = get_parent()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _process(delta: float) -> void:
	position += transform.x * 1000 * delta

func _on_body_entered(body: Node2D) -> void:
	if body == main.player:
		main.player_health -= 1
		#print(main.player_health)
		self.queue_free()
