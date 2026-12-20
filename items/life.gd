# life.gd
extends Area2D


func _ready():
	$AnimatedSprite2D.play("default")
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	GameState.lives += 1
	queue_free()
