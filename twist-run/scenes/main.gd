extends Node2D
const CACTUS = preload("res://scenes/cactus.tscn")

@onready var timer: Timer = $sc_cd
@onready var score: Label = $UI/Score
var points: int = 0
var st: float = 1.5
var end: float = 3.0
var rateC: float = 1.0
@onready var rate: float = 1.0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	score.text = "Score: " + str(points)
	

func place_cacti():
	var new_cacti = CACTUS.instantiate()
	var anims: AnimatedSprite2D = new_cacti.get_node("AnimatedSprite2D")
	new_cacti.global_position = Vector2(1234.0, 531.0)
	add_child(new_cacti)
	add_to_group("cacti")
	anims.frame = randi_range(0, 4)
	#new_cacti.hitboxswitch()
	$SpawnTime.wait_time = randf_range(st, end)


func _on_timer_timeout() -> void:
	place_cacti()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("cacti"):
		body.queue_free()


func _on_sccd_timeout() -> void:
	points += round(1 * rate)
	if points % 50 == 0:
		rate += 0.025
		st = 1.5 * (1 - (rate / (rate + 4)))
		end = 3.0 * (1 - (rate / (rate + 3.99)))
