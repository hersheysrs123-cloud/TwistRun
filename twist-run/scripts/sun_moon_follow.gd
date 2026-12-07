extends PathFollow2D

@onready var main = get_tree().root.get_node("main")
var speed: float = 20.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !main.switched:
		progress += speed * delta
	else:
		progress += -speed * delta
