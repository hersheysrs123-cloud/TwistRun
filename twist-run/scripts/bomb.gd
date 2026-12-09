extends Area2D

var speed: int = 200
var rot: int = 200
var rate: float = 1.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	rot = randi_range(1, 2)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	rate += 0.02
	position.y += speed * delta * rate
	if rot == 1:
		rotation += 4.5 * delta
	else:
		rotation += -4.5 * delta
