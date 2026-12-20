# floppy.gd
extends Area2D

@export var type: String = "floppy"
@export var value: int = 1


func _ready():
	$AnimatedSprite2D.play("default")
	body_entered.connect(_on_body_entered)


#func emerge():
#	monitoring = false
#	z_index = -1
#	var tween = create_tween()
#	tween.tween_property(self, "position:y", position.y - 16, 0.4)
#	await tween.finished
#	z_index = 0
#	monitoring = true


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	GameState.chips += value
	queue_free()
