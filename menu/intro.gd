# intro.gd
extends Control


func _ready():
	$ContinueButton.grab_focus()


func _on_continue_button_pressed() -> void:
	get_tree().change_scene_to_file("res://levels/it_closet.tscn")
