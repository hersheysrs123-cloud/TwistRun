extends Node2D
const CACTUS = preload("res://scenes/cactus.tscn")

@onready var timer: Timer = $sc_cd
@onready var score: Label = $UI/Score
@onready var high_score: Label = $UI/Highest
@onready var sun: AnimatedSprite2D = $Path2D/PathFollow2D/Sun
@onready var points = ScoreSaver.points
var st: float = 1.5
var end: float = 3.0
var rateC: float = 1.0
var spin_speed: float = 0.1
@onready var rate: float = 1.0

func _ready() -> void:
	get_tree().paused = false
	# Score Reset Dev Toggle
	# ScoreSaver.reset_score()
	high_score.text = "Highest: " + str(ScoreSaver.highest)

@warning_ignore("unused_parameter")

func _process(delta: float) -> void:
	score.text = "Score: " + str(int(points))
	sun.rotation += spin_speed * delta
		
# Cactus Placing function
func place_cacti():
	var new_cacti = CACTUS.instantiate()
	var anims: AnimatedSprite2D = new_cacti.get_node("AnimatedSprite2D")
	new_cacti.global_position = Vector2(1234.0, 531.0)
	add_child(new_cacti)
	add_to_group("cacti")
	anims.frame = randi_range(0, 4)
	$SpawnTime.wait_time = randf_range(st, end)

# Cactus Spawning
func _on_timer_timeout() -> void:
	place_cacti()

# Cactus Despawning
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("cacti"):
		body.queue_free()

# Score and Cactus Spawn time Calculator
func _on_sccd_timeout() -> void:
	points += int((round(1 * rate)))
	if int(points) % 50 == 0:
		rate += 0.025
		st = 1.5 * (1 - (rate / (rate + 4)))
		end = 3.0 * (1 - (rate / (rate + 3.99)))
		
# Game Restart
func restart():
	points = 0
	st = 1.5
	end = 3.0
	rateC = 1.0
	rate = 1.0
