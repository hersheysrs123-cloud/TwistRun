extends Node2D
const CACTUS = preload("res://scenes/cactus.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	

func place_cacti():
	var new_cacti = CACTUS.instantiate()
	new_cacti.global_position = Vector2(1234.0, 531.0)
	add_child(new_cacti)
	add_to_group("cacti")


func _on_timer_timeout() -> void:
	place_cacti()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("cacti"):
		body.queue_free()
