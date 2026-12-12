extends Area2D

const BULLET = preload("res://scenes/drone bullet.tscn")

var spawn: Vector2 = Vector2.ZERO
var can_shoot: bool = true
var curve_done: bool = false
var rotated: bool = false
var curve := Curve2D.new()
var distance_traveled: float = 0.0
var can_fall: bool = false

@onready var bullet: Area2D = $Bullet
@onready var main = get_parent()

func _ready() -> void:
	# Initialise rules
	can_fall = false
	can_shoot = true
	bullet.queue_free()
	# Random spawn location
	var spawn_x = randi_range(100, 800)
	var spawn_y = randi_range(150, 400)
	spawn = Vector2(spawn_x, spawn_y)
	# Follow cuved path to spawn
	curve.add_point(Vector2(915, 550), Vector2(randi_range(100, 300), randi_range(-200, -100)), Vector2(randi_range(100, 200), randi_range(-300, -100)))
	curve.add_point(spawn, Vector2(randi_range(100, 300), randi_range(-200, -100)), Vector2(randi_range(100, 200), randi_range(-300, -100)))

func _physics_process(delta: float) -> void:
	# Gravity and falling on deactivation (Minefield mode)
	if can_fall:
		position.y += get_gravity() * delta * 0.6
		rotation = 0
	if position.y >= 570.0:
		can_fall = false

func _process(delta: float) -> void:
	if can_fall:
		can_shoot = false
	
	# Movement and Rotation along curve
	if  distance_traveled >= curve.get_baked_length():
		global_position = curve.sample_baked(curve.get_baked_length(), true)
		curve_done = true
	else:
		distance_traveled += 300 * delta
		global_position = curve.sample_baked(distance_traveled, true)
		var curve_angle = global_position.direction_to(curve.sample_baked(distance_traveled + 5.0, true)).angle()
		rotation = lerp_angle(rotation, curve_angle, 5.0 * delta)
	
	# Rotate smoothly facing player
	if main.player and curve_done:
		var target_angle = global_position.direction_to(main.player.global_position).angle()
		rotation = lerp_angle(rotation, target_angle, 5.0 * delta)
		if abs(angle_difference(rotation, target_angle)) < 0.01:
			rotated = true
	
	spawn_bullet()

# Spawn Bullets continuously with 0.3s CD
func spawn_bullet():
	if can_shoot and rotated:
		var new_bullet = BULLET.instantiate()
		new_bullet.global_transform = global_transform
		new_bullet.scale *= 0.025
		get_parent().add_child(new_bullet)
		can_shoot = false
		await get_tree().create_timer(0.3).timeout
		can_shoot = true

func _on_body_entered(body: Node2D) -> void:
	#landmine blast
	if body == main.player:
		main.player_health -= 20
		self.queue_free()
	print(main.player_health)

# Timer for drone deactivation and minefield mode
func _on_timer_timeout() -> void:
	print("One should fall right about now")
	can_fall = true
	self.set_process(false)
