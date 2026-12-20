# roomba.gd
extends CharacterBody2D


# States
enum State {DRIVING, OPENING, ATTACKING, CLOSING}
var current_state = State.DRIVING


# variables
@export var speed = 50
@export var gravity = 900
@export var health := 3
@export var damage_amount := 1
@export var buster_scene: PackedScene
@export var attack_range := 250
@export var attack_cooldown := 2.0
@export var drop_item: PackedScene
@onready var muzzle: Marker2D = $Muzzle
#@onready var contact_area: Area2D = $ContactArea
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var left_limit: Marker2D = $LeftLimit
@onready var right_limit: Marker2D = $RightLimit
var player: Player = null
var facing = -1
var dead = false
var patrol_left_x: float
var patrol_right_x: float
var can_attack = true

#
func _ready():
	_find_player()
	patrol_left_x = left_limit.global_position.x
	patrol_right_x = right_limit.global_position.x
	sprite.play("drive")
	_update_facing()


#
func _get_drop() -> PackedScene:
	return drop_item


#
func _spawn_drop() -> void:
	var scene := _get_drop()
	if scene == null:
		return
	var drop := scene.instantiate()
	drop.global_position = global_position
	get_tree().current_scene.add_child.call_deferred(drop)


#
func _physics_process(delta):
	if dead:
		return
	velocity.y += gravity * delta
	match current_state:
		State.DRIVING:
			_drive()
			if can_attack and is_instance_valid(player):
				if global_position.distance_to(player.global_position) <= attack_range:
					_start_attack()
		State.OPENING, State.ATTACKING, State.CLOSING:
			velocity.x = 0
	move_and_slide()
	if current_state == State.DRIVING:
		_check_patrol_limits()
	if position.y > 10000:
		queue_free()


#
func _drive():
	velocity.x = facing * speed
	_update_facing()


#
func _update_facing():
	sprite.flip_h = facing < 0


#
func _check_patrol_limits():
	if is_on_wall():
		facing *= -1
		_update_facing()
	elif patrol_left_x == patrol_right_x:
		pass
	elif facing < 0 and global_position.x <= patrol_left_x:
		facing = 1
		_update_facing()

	elif facing > 0 and global_position.x >= patrol_right_x:
		facing = -1
		_update_facing()


#
func _find_player():
	player = get_tree().get_first_node_in_group("player") as Player


#
func _start_attack():
	if current_state != State.DRIVING or not can_attack:
		return

	can_attack = false
	current_state = State.OPENING
	velocity.x = 0
	sprite.play("open")


func _attack_cooldown():
	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true


#
func _shoot():
	if not is_instance_valid(player):
		_find_player()

	if is_instance_valid(player) and buster_scene != null:
		var dir = muzzle.global_position.direction_to(player.global_position)

		# Only shoot if the player is in front
		if sign(dir.x) == facing:
			var buster = buster_scene.instantiate()
			get_parent().add_child(buster)
			buster.global_position = muzzle.global_position
			buster.direction = dir

	current_state = State.CLOSING
	sprite.play("close")


#
func _on_animated_sprite_2d_animation_finished():
	if dead:
		if sprite.animation == "death":
			queue_free()
		return

	match current_state:
		State.OPENING:
			current_state = State.ATTACKING
			sprite.play("attack")
			_shoot()

		State.CLOSING:
			current_state = State.DRIVING
			sprite.play("drive")
			_attack_cooldown()


#
func take_damage(amount: int = 1):
	if dead:
		return

	health -= amount

	if health <= 0:
		dead = true
		sprite.play("death")
		$EnemyHitSound.play()
		$CollisionShape2D.set_deferred("disabled", true)
#		contact_area.set_deferred("monitoring", false)
		set_physics_process(false)
		_spawn_drop()
		queue_free()
