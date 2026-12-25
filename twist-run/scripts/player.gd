extends CharacterBody2D

@onready var main = get_parent()
@onready var pauseButton: Button = $"../UI/PauseButton"
@onready var screen = $VisibleOnScreenNotifier2D

const SPEED = 300.0
const JUMP_VELOCITY = -1000.0

var ducked: bool = false
var active_tweens: Array[Tween] = []
var dj_count: int = 2

func _ready() -> void:
	get_tree().paused = false
	
func _process(_delta: float) -> void:
	# Pause.
	if Input.is_action_just_pressed("Pause") and main.can_pause:
		get_tree().paused = !get_tree().paused
		if main.movable:
			main.can_move = !main.can_move
		main.can_jump = !main.can_jump
	
	if !screen.is_on_screen():
		main.game_over()
	
func _physics_process(delta: float) -> void:
	# Stop all movement.
	if !main.can_move and !main.can_jump:
		velocity = Vector2.ZERO
		move_and_slide()
		return
		
	# Gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_pressed("jump") and is_on_floor() and main.can_jump and !ducked:
		velocity.y = JUMP_VELOCITY
		# Stretch and Squish animation while Jumping
		var tween := create_tween()
		active_tweens.append(tween)
		tween.finished.connect(func(): active_tweens.erase(tween))
		tween.tween_property(self, "scale:y", 1.15, 0.25)
		tween.tween_property(self, "scale:y", 1.0, 0.25)
		tween.tween_property(self, "scale:y", 0.8, 0.2)
		tween.tween_property(self, "scale:y", 1.0, 0.2)
		
	# Handle double jump.
	if Input.is_action_just_pressed("jump") and main.double_jump and main.can_jump and !ducked:
		if is_on_floor(): 
			dj_count = 2
		if dj_count > 0:
			velocity.y = JUMP_VELOCITY
			# Stretch and Squish animation while Jumping
			var tween := create_tween()
			active_tweens.append(tween)
			tween.finished.connect(func(): active_tweens.erase(tween))
			tween.tween_property(self, "scale:y", 1.15, 0.25)
			tween.tween_property(self, "scale:y", 1.0, 0.25)
			tween.tween_property(self, "scale:y", 0.8, 0.2)
			tween.tween_property(self, "scale:y", 1.0, 0.2)
			dj_count -= 1

	# Handle duck.
	if Input.is_action_just_pressed("duck") and main.can_jump:
		ducked = true
		velocity.y = SPEED * 0.25
		duck(0.15)
	
	if Input.is_action_just_released("duck"):
		ducked = false
		unduck(0.15)
	
	# Handle movement.
	var direction := Input.get_axis("left", "right")
	if direction and main.can_move:
		velocity.x = direction * SPEED
	elif main.can_move:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	move_and_slide()

# Duck
func duck(duration: float) -> void:
	clear_tweens()
	var tween := create_tween()
	tween.tween_property(self, "scale:y", 0.5, duration)

# Revert back to normal
func unduck(duration: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "scale:y", 1.0, duration)

# Clear All Tweens
func clear_tweens():
	for tween in active_tweens:
		if tween and tween.is_valid():
			tween.kill()
	active_tweens.clear()

# Pause Button
func _on_pause_button_pressed() -> void:
	if main.can_pause:
		var tween := create_tween()
		pauseButton.pivot_offset = Vector2(204, 54) / 2.0
		# Pause Button Shrink -> Grow -> Original Animation
		tween.tween_property(pauseButton, "scale", Vector2(0.85, 0.85), 0.15)
		tween.tween_property(pauseButton, "scale", Vector2(1.05, 1.05), 0.15)
		tween.tween_property(pauseButton, "scale", Vector2.ONE, 0.15)
		get_tree().paused = !get_tree().paused
		if main.movable:
			main.can_move = !main.can_move
		main.can_jump = !main.can_jump

# Switch! Stamp
func animate_stamp():
	# Random Coordinates
	main.stamp.show()
	var x_pos: float = randf_range(176.0, 1000.0)
	main.stamp.position = Vector2(x_pos, randf_range(200.0, 375.0))
	main.stamp.scale = Vector2(14, 14)
	# Rotation based on X position (purely aesthetic)
	if x_pos > 576.0:
		main.stamp.rotation = deg_to_rad(randf_range(1, 15))
	elif x_pos < 576.0:
		main.stamp.rotation = deg_to_rad(randf_range(-15, -1))
	else:
		main.stamp.rotation = deg_to_rad(0)
	# Stamp Animation
	var tween := create_tween()
	tween.tween_property(main.stamp, "scale", Vector2(8.5, 8.5), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(main.stamp, "scale", Vector2(10, 10), 0.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
