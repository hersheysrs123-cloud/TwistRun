extends Node2D

@onready var main = get_tree().root.get_node("main")

func _ready() -> void:
	pass # Replace with function body.


func _on_area_2d_body_entered(body: Node2D) -> void:
	get_tree().paused = true

# Game Restarter
func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused and event.is_action_pressed("Restart"):
		print("Restarted")
		get_tree().paused = false
		main.restart()
		get_tree().change_scene_to_file.call_deferred("res://scenes/main.tscn")
