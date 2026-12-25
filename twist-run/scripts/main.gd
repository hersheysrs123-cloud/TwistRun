extends Node2D

# Preloaded Scenes for Instantiation
const CACTUS = preload("res://scenes/cactus.tscn")
const SPIKE = preload("res://scenes/spike.tscn")
const ARROW = preload("res://scenes/arrow.tscn")
const BOMB = preload("res://scenes/bomb.tscn")
const B_SPIKE = preload("res://scenes/boss spike.tscn")
const DRONE = preload("res://scenes/drone.tscn")

@export var Player: CharacterBody2D

# Declare Nodes From Scene
@onready var player: CharacterBody2D = $Player
@onready var mainCactus: CharacterBody2D = $Cactus
@onready var mainSpike: CharacterBody2D = $Spike
@onready var mainArrow: CharacterBody2D = $Arrow
@onready var timer: Timer = $sc_cd
@onready var score: Label = $UI/Score
@onready var high_score: Label = $UI/Highest
@onready var sun: AnimatedSprite2D = $Path2D/PathFollow2D/Sun
@onready var msgbox: Label = $UI/MessageBox
@onready var pauseButton: Button = $UI/PauseButton
@onready var escapeBox: Area2D = $Area2D
@onready var stamp: Sprite2D = $Stamp
@onready var bg_blue: Sprite2D = $"background blue"
@onready var bg_dark: Sprite2D = $"background dark"
@onready var win: Sprite2D = $"you win"
@onready var lose: Sprite2D = $"you lose"
@onready var pause_scene: Node2D = $pause

@onready var boss: CharacterBody2D = $Boss
@onready var boss_timer: Timer = $boss_attack
@onready var bomb: Area2D = $bomb
@onready var drone: Area2D = $drone
@onready var boss_spike: Area2D = $boss_spike
@onready var boss_lifetime: Timer = $boss_time

# Score Variable
@onready var points = ScoreSaver.points

# Booleans for Game Rules
var double_jump: bool = false	# CHANGE TO FALSE LATER
var can_move: bool = false	# CHANGE TO FALSE LATER
var can_jump: bool = true
var switched: bool = false
var just_switched: bool = false
var spawning_allowed: bool = true
var switching_allowed: bool = true
var first_time: bool = true
var can_pause: bool = true
var movable: bool = false
# Infinite Mode Toggle
@onready var inf_mode = ScoreSaver.infinite

# Game Progression Variables
var C_points: float = 0.0
var flip_score: int = 0
var st: float = 1.5
var end: float = 3.0
var spin_speed: float = 0.1
var spawn_pick: int = 0

@onready var rate: float = 1.0
@onready var rate_S: float = 1.0

# Obstacle Collisions Dev Toggle 
@onready var obstacle_collisions: bool = true	# CHANGE TO TRUE LATER

# Teleportation Threshold (DEBUG)
var tp_threshold: int = 9900

# Underground Esacpe
var escape_threshold: int = 0
var underground_escaped: bool = false

# Boss Mode
var boss_mode: bool = false
var attacks: int = 4
var drones: int = 5
var C_attack: int = 0
var player_health: float = 100.0
var start_countdown: bool = false

func _ready() -> void:
	# Set Initial Game Rules
	get_tree().paused = false
	can_move = false # CHANGE TO FALSE LATER
	double_jump = false # CHANGE TO FALSE LATER
	can_jump = true
	
	# Hide the non-script instantiated obstacles
	mainCactus.hide()
	mainSpike.hide()
	mainArrow.hide()
	
	# Initialise escape threshold for Underground Escape
	escape_threshold = randi_range(4000, 6000)
	escapeBox.global_position = Vector2(1170.0, 595.0)
	
	# Score Reset Dev Toggle
	# ScoreSaver.reset_score()
	
	high_score.text = "Highest: " + str(ScoreSaver.highest)
	msgbox.hide()
	stamp.hide()
	boss.hide()
	bomb.hide()
	boss_spike.hide()
	drone.hide()
	drone.queue_free()
	win.hide()
	lose.hide()
	bg_dark.hide()
	bg_blue.show()
	
	# Score threshold for the first Switch
	flip_score = randi_range(300, 600)

@warning_ignore("unused_parameter")

func _process(delta: float) -> void:
	score.text = "Score: " + str(int(points))
	
	# Switch rotation direction based on current direction
	if !switched:
		sun.rotation += spin_speed * delta
	else:
		sun.rotation += -spin_speed * delta
	
	# Flip Direction based on flip threshold OR Debug Key
	#Input.is_action_just_pressed("debug_flip")
	if flip_score < 1:
		if switching_allowed:
			switch_dir()
			first_time = false
		else:
			switched = false
	
	# Teleport to a score based on a set variable (FOR DEBUG)
	#if Input.is_action_just_pressed("TP-Score"):
		#tp_score()

	# Storyline and ability unlock
	if first_time and points == 100:
		msgbox.show()
		msgbox.text = "Hmmm... this seems like a boring\nchrome dino ripoff..."
	if first_time and points == 150:
		msgbox.text = "Wait! I sense some kind of energy..."
	if first_time and points == 200:
		msgbox.text = "Hold on-\nMy second brain cell seems to have activated!"
	
	# Activate Movement
	if first_time and points == 250:
		msgbox.text = "I can move left and right!!! (A / D)\n This is getting interesting..."
	if points == 250:
		can_move = true
		movable = true
	
	# First Switch
	if first_time and flip_score < 5:
		msgbox.text = "Beware-the energy has returned.\nThis warning won't last long next time.\nOne Second Of Invinicibility Granted."
	
	# Activate Double Jump
	if points == 1000:
		msgbox.show()
		msgbox.text = "I can double jump..?"
		double_jump = true

	# Score animation on every 100 point increase
	if points % 100 == 0 and points != 0:
		var tween := create_tween()
		tween.tween_property(score, "scale", Vector2(1.2, 1.2), 0.15)
		tween.tween_property(score, "scale", Vector2.ONE, 0.15)
	
	# Underground Escape Box spawn trigger based on threshold
	if escapeBox and points > escape_threshold and points < 6500 and !inf_mode:
		if !switched:
			escapeBox.position.x -= 5
			switching_allowed = false
		else:
			escapeBox.position.x += 5
			switching_allowed = false
	
	# BOSS MODE
	if points >= 10000 and !boss_mode and !inf_mode:
		boss_mode = true
		activate_boss()
		boss_lifetime.start()
		msgbox.show()
		msgbox.text = "The EYE has escaped!\nIt's coming for the YOU! \nSurvive for 2.5 minutes while it gets overriden it!"
		await get_tree().create_timer(10).timeout
		start_countdown = true
	
	if boss_mode and start_countdown:
		msgbox.text = "Survive for " + str(snapped(boss_lifetime.time_left, 1)) + "s.\nHealth: " + str(player_health)
	
	if points >= 9500:
		switching_allowed = false
		if boss_mode:
			switched = false
	
	if points >= 10000 and !boss_mode:
		switching_allowed = true
	
	if player_health < 1:
		game_over()

# Game Restart
func restart():
	points = 0
	C_points = 0.0
	st = 1.5
	end = 3.0
	rate = 1.0
	rate_S = 1.0

# Score Teleporter (DEBUG)
func tp_score():
	while points < tp_threshold:
		_on_sccd_timeout()
	

# Cactus Placing Function
func place_cacti():
	var new_cacti = CACTUS.instantiate()
	
	# Declare required nodes
	var anims: AnimatedSprite2D = new_cacti.get_node("AnimatedSprite2D")
	var hitbox: CollisionPolygon2D = new_cacti.get_node("Area2D/area2dHitbox")
	var collision: CollisionPolygon2D = new_cacti.get_node("CollisionShape2D")
	
	# Set spawn position based on direction
	if switched == false:
		new_cacti.global_position = Vector2(1234.0, 528.0)
	else:
		new_cacti.global_position = Vector2(-66.0, 528.0)
		
	add_child(new_cacti)
	new_cacti.add_to_group("cacti")
	
	# Set Cacti type and change hitbox accordingly
	anims.frame = randi_range(0, 4)
	if anims.frame == 0:
		var points0 = PackedVector2Array([
			Vector2(-5.5, 8.0),
			Vector2(-5.5, -13.0),
			Vector2(6.5, -13.0),
			Vector2(6.5, 8.0)
		])
		hitbox.polygon = points0
		hitbox.position = Vector2(-0.5, 8.0)
		collision.polygon = points0
		collision.position = Vector2(-0.5, 8.0)
	elif anims.frame == 1:
		var points1 = PackedVector2Array([
			Vector2(-4.5, 8.0),
			Vector2(-4.5, -8.0),
			Vector2(4.5, -8.0),
			Vector2(4.5, 8.0)
		])
		hitbox.polygon = points1
		hitbox.position = Vector2(-0.5, 8.0)
		collision.polygon = points1
		collision.position = Vector2(-0.5, 8.0)
	elif anims.frame == 2:
		var points2 = PackedVector2Array([
			Vector2(-10.5, 8.0),
			Vector2(-10.5, -13.0),
			Vector2(1.5, -13.0),
			Vector2(1.5, -11.0),
			Vector2(12.5, -11.0),
			Vector2(12.5, 8.0)
		])
		hitbox.polygon = points2
		hitbox.position = Vector2(-0.5, 8.0)
		collision.polygon = points2
		collision.position = Vector2(-0.5, 8.0)
	elif anims.frame == 3:
		var points3 = PackedVector2Array([
			Vector2(-11.5, 8.0),
			Vector2(-11.5, -8.0),
			Vector2(-5.5, -8.0),
			Vector2(-5.5, -12.0),
			Vector2(6.5, -12.0),
			Vector2(6.5, -4.0),
			Vector2(11.5, -4.0),
			Vector2(11.5, 8.0)
		])
		hitbox.polygon = points3
		hitbox.position = Vector2(-0.5, 8.0)
		collision.polygon = points3
		collision.position = Vector2(-0.5, 8.0)
	else:
		var points4 = PackedVector2Array([
			Vector2(-7.5, 8.0),
			Vector2(-7.5, -3.0),
			Vector2(-2.5, -3.0),
			Vector2(-2.5, -9.0),
			Vector2(4.5, -9.0),
			Vector2(4.5, 0.0),
			Vector2(8.5, -0.0),
			Vector2(8.5, 8.0)
		])
		hitbox.polygon = points4
		hitbox.position = Vector2(-0.5, 8.0)
		collision.polygon = points4
		collision.position = Vector2(-0.5, 8.0)
	
	# Reset time to spawn next obstacle
	$SpawnTime.wait_time = randf_range(st, end)

# Spike Placing Function
func place_spikes():
	var new_spike = SPIKE.instantiate()
	
	# Set spawn position based on direction
	if switched == false:
		new_spike.global_position = Vector2(1234.0, 528.0)
	else:
		new_spike.global_position = Vector2(-66.0, 528.0)
	
	add_child(new_spike)
	new_spike.add_to_group("spikes")
	
	# Reset time to spawn next obstacle
	$SpawnTime.wait_time = randf_range(st, end)

# Arrow Placing Function
func place_arrows():
	var new_arrow = ARROW.instantiate()
	
	# Set spawn height, position and rotation based on direction
	var spawn_y = randf_range(480.0,580.0)
	if switched == false:
		new_arrow.global_position = Vector2(1234.0, spawn_y)
		new_arrow.rotation = deg_to_rad(-45.0)
	else:
		new_arrow.global_position = Vector2(-66.0, spawn_y)
		new_arrow.rotation = deg_to_rad(135.0)
	add_child(new_arrow)
	new_arrow.add_to_group("arrows")
	
	# Reset time to spawn next obstacle
	$SpawnTime.wait_time = randf_range(st, end)
	
# Obstacle Spawner
func _on_timer_timeout() -> void:
	if spawning_allowed:
		spawn_pick = randi_range(1,3)
		if spawn_pick == 1:
			place_cacti()
		elif spawn_pick == 2:
			place_spikes()
		elif spawn_pick == 3:
			place_arrows()

# Obstacle Despawning (when leaving screen)
func _on_end_wall_left_body_entered(body: Node2D) -> void:
	if body.is_in_group("cacti"):
		body.queue_free()
	if body.is_in_group("spikes"):
		body.queue_free()
	if body.is_in_group("arrows"):
		body.queue_free()

func _on_end_wall_right_body_entered(body: Node2D) -> void:
	if body.is_in_group("cacti"):
		body.queue_free()
	if body.is_in_group("spikes"):
		body.queue_free()
	if body.is_in_group("arrows"):
		body.queue_free()
		
# Score and Obtacle spawn time calculator
func _on_sccd_timeout() -> void:
	for i in range(points, C_points):
		# Gradual Score increase
			# 1) For smooth increase on screen
			# 2) For the difficulty increase to function properly
		if points < C_points:
			points += 1
			# Difficulty Increase
			if int(points) % 50 == 0:
				rate = snapped(rate, 0.001) + 0.025
				if rate < 4.025:
					rate_S = rate
				# Underground Score Bonus
				elif underground_escaped:
					rate_S = rate - 1
				#print("Rate: ", rate, ", Speed Rate: ", rate_S)
				# Obstacle Spawn Time Calculator
				st = 1.5 * (1 - (rate_S / (rate_S + 4)))
				end = 3.0 * (1 - (rate_S / (rate_S + 3.99)))
	# Actual score increase and Switch threshold score countdwon
	C_points += int((round(1 * rate)))
	flip_score -= int((round(1 * rate)))

# Direction Switch
func switch_dir():
	get_tree().paused = true
	switched = !switched
	
	# Switch! Stamp
	player.animate_stamp()
	
	# First time gets longer invincibility
	if first_time:
		await get_tree().create_timer(4.0).timeout
	await get_tree().create_timer(1.0).timeout
	# Clear all obstacles
	for cactus in get_tree().get_nodes_in_group("cacti"):
		cactus.queue_free()
	for spike in get_tree().get_nodes_in_group("spikes"):
		spike.queue_free()
	for arrow in get_tree().get_nodes_in_group("arrows"):
		arrow.queue_free()
	
	msgbox.hide()
	get_tree().paused = false
	print("Switched!")
	stamp.hide()
	
	# Recalculate threshold for next switch
	flip_score = randi_range(300, 500)
	
	# Reposition Escape Box based on direction
	if !switched and escapeBox:
		escapeBox.global_position = Vector2(1170.0, 595.0)
	elif escapeBox:
		escapeBox.global_position = Vector2(-130.0, 595.0)

# Underground Escape
func _on_dropdown_body_entered(_body: Node2D) -> void:
	if points > 4000 and player.ducked:
		# Disable rules in Underground Escape 
		underground_escaped = true
		print("Escaped Underground 👻")
		obstacle_collisions = false
		spawning_allowed = false
		switching_allowed = false
		bg_blue.hide()
		bg_dark.show()
		for cactus in get_tree().get_nodes_in_group("cacti"):
			cactus.queue_free()
		for spike in get_tree().get_nodes_in_group("spikes"):
			spike.queue_free()
		for arrow in get_tree().get_nodes_in_group("arrows"):
			arrow.queue_free()
		# 15 Seconds of peace
		print("15 seconds of peace + bonus score rate")
		msgbox.show()
		msgbox.text = "15 seconds of peace + bonus score rate"
		rate += 1
		await get_tree().create_timer(15.0).timeout
		# Remove score bonus and enable rules
		underground_escaped = false
		rate -= 1
		print("Back to the hustle")
		msgbox.text = "Back to the hustle"
		bg_dark.hide()
		bg_blue.show()
		obstacle_collisions = true# CHANGE TO TRUE LATER
		spawning_allowed = true
		switching_allowed = true
		await get_tree().create_timer(5.0).timeout
		msgbox.hide()

# BOSS MODE 😈
func activate_boss():
	# Disable game rules to prepare for boss fight
	print("BOSS MODE 😈")
	obstacle_collisions = false
	spawning_allowed = false
	switching_allowed = false
	switched = false
	timer.one_shot = false
	timer.stop()
	points = 10000
	score.scale = Vector2.ONE
	# Initialise Boss
	boss.global_position = Vector2(915.0, 435.0)
	boss.show()
	boss_timer.start(5)

# Boss Attack Cooldown
func _on_boss_attack_timeout() -> void:
	# Max Drones spawnable = 5
	if drones < 1:
		attacks = 2
	# Random attack chooser
	C_attack = randi_range(1, attacks)
	if C_attack == 1:
		for i in range(10):
			let_it_rain()
			await get_tree().create_timer(0.25).timeout
	if C_attack == 2:
		for i in range(5):
			spike_barrage()
			await get_tree().create_timer(0.25).timeout
	if C_attack == 3:
		spawn_drone()
		drones -= 1
	print(player_health)

# Boss Attack 1: Bomb Rain
func let_it_rain():
	var new_bomb = BOMB.instantiate()
	# Pick random X spawn
	var spawn_x: float = randf_range(70, 700)
	new_bomb.global_position = Vector2(spawn_x, -10.0)
	add_child(new_bomb)

# Boss Attack 2: Spike Barrage
func spike_barrage():
	var new_b_spike = B_SPIKE.instantiate()
	# Pick random X spawn
	var spawn_x: float = randf_range(70, 700)
	new_b_spike.global_position = Vector2(spawn_x, 600)
	add_child(new_b_spike)
	# Rising and retreating animations
	var tween1 := create_tween()
	tween1.tween_property(new_b_spike, "scale:y", 5.0, 0.5)
	await get_tree().create_timer(3).timeout
	var tween2 := create_tween()
	tween2.tween_property(new_b_spike, "scale:y", 0.5, 0.25)
	await get_tree().create_timer(0.25).timeout
	new_b_spike.queue_free()

func spawn_drone():
	var new_drone = DRONE.instantiate()
	# Initialise starting position
	new_drone.global_position = Vector2(915.0, 550.0)
	add_child(new_drone)

# Yay! You Win! =D
func _on_boss_time_timeout() -> void:
	msgbox.text = "YOU WIN"
	win.show()
	self.set_process(false)
	await get_tree().create_timer(10).timeout
	get_tree().paused = true
	self.queue_free()

# Game Over :(
func game_over():
	lose.show()
	pause_scene._on_area_2d_body_entered(player)
