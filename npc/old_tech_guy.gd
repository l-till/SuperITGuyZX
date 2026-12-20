# oldtechguy.gd
extends Node2D


func _ready():
	$Dialogue.hide()
	$AnimatedSprite2D.play("idle")


func _on_interaction_area_body_entered(body) -> void:
	if body is Player:
		$Dialogue.show()



func _on_interaction_area_body_exited(body) -> void:
	if body is Player:
		$Dialogue.hide()
