# boss.gd
extends CharacterBody2D


# ==================================================
# STATES
# ==================================================

enum State {IDLE, SHOOTING, JUMPING, PRINTING}
var current_state = State.IDLE


# ==================================================
# VARIABLES
# ==================================================

@export var gravity = 900.0
@export var health := 20

@export var buster_scene: PackedScene
@export var minion_scene: PackedScene

@export var attack_range := 300.0
@export var attack_cooldown := 2.0

@export var jump_speed := -500.0
@export var jump_horizontal_speed := 300.0

@export var max_minions := 3

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var muzzle: Marker2D = $Muzzle
@onready var print_spawn_point: Marker2D = $PrintSpawnPoint
@onready var left_limit: Marker2D = $LeftLimit
@onready var right_limit: Marker2D = $RightLimit


# ==================================================
# TRACKING
# ==================================================

var player: Player = null

var facing = -1
var jump_direction = 1

var dead = false
var can_attack = true
var jump_started = false

var previous_attack = -1

var patrol_left_x: float
var patrol_right_x: float


# ==================================================
# READY
# ==================================================

func _ready() -> void:

	_find_player()

	patrol_left_x = left_limit.global_position.x
	patrol_right_x = right_limit.global_position.x

	sprite.play("idle")

	_update_facing()


# ==================================================
# PHYSICS
# ==================================================

func _physics_process(delta: float) -> void:

	if dead:
		return

	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# Handle movement
	match current_state:

		State.IDLE, State.SHOOTING, State.PRINTING:
			velocity.x = 0

		State.JUMPING:
			velocity.x = jump_direction * jump_horizontal_speed

	move_and_slide()

	# Keep boss inside arena
	if current_state == State.JUMPING:

		if global_position.x <= patrol_left_x:
			global_position.x = patrol_left_x
			velocity.x = 0

		elif global_position.x >= patrol_right_x:
			global_position.x = patrol_right_x
			velocity.x = 0

		# Finish jump when landing
		if jump_started and is_on_floor():
			_finish_jump()

	# Check player distance
	if current_state == State.IDLE and can_attack:

		if not is_instance_valid(player):
			_find_player()

		if is_instance_valid(player):

			if global_position.distance_to(player.global_position) <= attack_range:
				_start_attack()

	# Remove boss if it falls out of the level
	if global_position.y > 10000:
		queue_free()


# ==================================================
# PLAYER
# ==================================================

func _find_player() -> void:

	player = get_tree().get_first_node_in_group("player") as Player


func _face_player() -> void:

	if not is_instance_valid(player):
		_find_player()

	if not is_instance_valid(player):
		return

	if player.global_position.x < global_position.x:
		facing = -1
	else:
		facing = 1

	_update_facing()


func _update_facing() -> void:

	sprite.flip_h = facing < 0


# ==================================================
# ATTACK SELECTION
# ==================================================

func _start_attack() -> void:

	if current_state != State.IDLE or not can_attack:
		return

	can_attack = false

	var attacks = [
		State.SHOOTING,
		State.JUMPING,
		State.PRINTING
	]

	# Avoid repeating the previous attack
	attacks.erase(previous_attack)

	var selected_attack = attacks.pick_random()

	previous_attack = selected_attack

	match selected_attack:

		State.SHOOTING:
			_start_shoot()

		State.JUMPING:
			_start_jump()

		State.PRINTING:
			_start_print()
	print("Boss selected attack: ", selected_attack)

# ==================================================
# SHOOT ATTACK
# ==================================================

func _start_shoot() -> void:

	current_state = State.SHOOTING

	_face_player()

	sprite.play("shoot")


func _shoot() -> void:

	if not is_instance_valid(player):
		_find_player()

	if is_instance_valid(player) and buster_scene != null:

		# Calculate direction toward player
		var dir = muzzle.global_position.direction_to(player.global_position)

		# Spawn projectile
		var buster = buster_scene.instantiate()

		get_parent().add_child(buster)

		buster.global_position = muzzle.global_position

		# Give projectile its direction
		buster.direction = dir

	_finish_attack()


# ==================================================
# JUMP ATTACK
# ==================================================

func _start_jump() -> void:

	current_state = State.JUMPING
	_update_facing()
	facing = jump_direction
	sprite.play("jump")
	jump_started = true
	velocity.y = jump_speed
	velocity.x = jump_direction * jump_horizontal_speed


func _finish_jump() -> void:

	if not jump_started:
		return

	jump_started = false

	velocity.x = 0

	jump_direction *= -1

	_finish_attack()


# ==================================================
# PRINT ATTACK
# ==================================================

func _start_print() -> void:
	current_state = State.PRINTING
	_face_player()
	sprite.play("print")
	await get_tree().create_timer(1).timeout
	_spawn_minion()


func _spawn_minion() -> void:
	if minion_scene == null:
		return
	
	var minions = get_tree().get_nodes_in_group("printer_minion")
	if minions.size() >= max_minions:
		return
	
	# Create minion
	var minion = minion_scene.instantiate()
	get_parent().add_child(minion)
	minion.global_position = print_spawn_point.global_position
	minion.add_to_group("printer_minion")
	minion.velocity.y = -250.0
	minion.velocity.x = facing * 250.0
	

# ==================================================
# ANIMATION FINISHED
# ==================================================

func _on_animated_sprite_2d_animation_finished() -> void:

	if dead:
		return

	match current_state:

		State.SHOOTING:
			_shoot()

		State.PRINTING:
			_finish_attack()

		State.JUMPING:
			# Repeat jump animation if still airborne
			if not is_on_floor():
				sprite.play("jump")


# ==================================================
# FINISH ATTACK
# ==================================================

func _finish_attack() -> void:
	print("Boss finished attack")

	current_state = State.IDLE

	velocity.x = 0

	sprite.play("idle")

	_attack_cooldown()


func _attack_cooldown() -> void:

	can_attack = false

	await get_tree().create_timer(attack_cooldown).timeout

	if dead or not is_inside_tree():
		return

	can_attack = true


# ==================================================
# DAMAGE
# ==================================================

func take_damage(amount: int = 1) -> void:

	if dead:
		return

	health -= amount

	if health <= 0:

		dead = true

		velocity = Vector2.ZERO

		$CollisionShape2D.set_deferred("disabled", true)

		set_physics_process(false)

		queue_free()
		GameState.win()
