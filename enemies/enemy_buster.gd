# enemy_buster.gd
extends Area2D

@export var speed := 200
@export var damage_amount = 3
var direction := Vector2.ZERO


func _physics_process(delta):
	position += direction * speed * delta


func _on_body_entered(body):
	if body is Player:
		body.hurt(damage_amount)
		print("player torched")
	queue_free()
