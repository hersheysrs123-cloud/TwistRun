extends Control

func _ready() -> void:
	$VBoxContainer/Normal.pressed.connect(_on_normal_pressed)
	$VBoxContainer/Infinite.pressed.connect(_on_infinite_pressed)
	$VBoxContainer/Start.pressed.connect(_on_start_pressed)

func _process(_delta: float) -> void:
	pass

func _on_normal_pressed() -> void:
	ScoreSaver.infinite = false
	print("Normal Mode")

func _on_infinite_pressed() -> void:
	ScoreSaver.infinite = true
	print("Infinite Mode")

func _on_start_pressed():
	$VBoxContainer/Normal.hide()
	$VBoxContainer/Infinite.hide()
	$VBoxContainer/Start.hide()
	get_tree().change_scene_to_file("res://scenes/main.tscn")
