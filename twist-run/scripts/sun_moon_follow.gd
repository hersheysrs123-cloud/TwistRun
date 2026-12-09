extends PathFollow2D

@onready var main = get_tree().root.get_node("main")
var speed: float = 20.0

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	# Movement based on current direction
	if !main.switched:
		progress += speed * delta
	else:
		progress += -speed * delta
