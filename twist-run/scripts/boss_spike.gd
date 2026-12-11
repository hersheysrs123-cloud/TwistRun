extends Area2D

@onready var main = get_parent()

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	pass

func _on_body_entered(body: Node2D) -> void:
	# add sounds and animation
	if body == main.player:
		main.player_health -= 10
