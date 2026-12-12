extends CharacterBody2D

@onready var main = get_parent()

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	_on_area_2d_body_entered(main.bg_blue)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body == main.player:
		main.player_health -= 35
