extends Node2D

@onready var main = get_tree().root.get_node("main")

func _ready() -> void:
	pass


func _on_area_2d_body_entered(_body: Node2D) -> void:
	ScoreSaver.load_score()
	if main.points > ScoreSaver.highest:
		ScoreSaver.highest = main.points
		ScoreSaver.save_score()
	main.high_score.text = "Highest: " + str(ScoreSaver.highest)
	main.score.text = "Score: " + str(int(main.points))
	var tween := create_tween()
	tween.tween_property(main.highest, "scale", Vector2(1.2, 1.2), 0.15)
	tween.tween_property(main.highest, "scale", Vector2.ONE, 0.15)
	print("Score: ", main.points, ", ", "Highest: ", ScoreSaver.highest)
	main.can_move = false
	main.can_jump = false
	get_tree().paused = true
	print("Dead. OOF!")

# Game Restarter
func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused and event.is_action_pressed("Restart"):
		print("Restarted")
		get_tree().paused = false
		main.restart()
		get_tree().change_scene_to_file.call_deferred("res://scenes/main.tscn")
