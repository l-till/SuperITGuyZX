# game_over.gd
extends Control

func _ready() -> void:
	await get_tree().create_timer(5.0).timeout
	$CenterContainer/Menu/YesButton.grab_focus()

func _on_yes_pressed() -> void:
	SaveManager.save_game()
	get_tree().change_scene_to_file("res://menu/try_again.tscn")

func _on_no_pressed() -> void:
	get_tree().change_scene_to_file("res://menu/try_again.tscn")
