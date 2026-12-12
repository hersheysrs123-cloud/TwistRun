extends Area2D

@onready var main = get_parent()

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	position += transform.x * 1200 * delta

func _on_body_entered(body: Node2D) -> void:
	if body == main.player:
		main.player_health -= 1
		#print(main.player_health)
		self.queue_free()
