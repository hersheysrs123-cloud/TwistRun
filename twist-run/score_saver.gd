extends Node

@onready
var highest: int = 1
const PATH = "user://HighScore.save"
var points: int = 0
var infinite: bool = false

func _ready() -> void:
	load_score()

# Score Saver
func save_score():
	var save_file = FileAccess.open(PATH, FileAccess.WRITE)
	if save_file:
		save_file.store_32(highest)
		save_file.close()

# Score Loader
func load_score():
	if not FileAccess.file_exists(PATH):
		highest = 0
		return
	var save_file = FileAccess.open(PATH, FileAccess.READ)
	if save_file:
		highest = save_file.get_32()
		save_file.close()

# Score Resetter
func reset_score():
	var save_file = FileAccess.open(PATH, FileAccess.WRITE)
	if save_file:
		save_file.store_32(0)
		save_file.close()
