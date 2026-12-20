# play.gd
extends Control

#
const SAVE_PATH := "user://savegame.data"
@onready var continue_button: Button = $CenterContainer/Menu/ContinueButton



#
func _ready() -> void:
	continue_button.visible = FileAccess.file_exists(SAVE_PATH)
	if continue_button.visible:
		$CenterContainer/Menu/ContinueButton.grab_focus()
	else:
		$CenterContainer/Menu/NewGameButton.grab_focus()


#
func _on_continue_button_pressed() -> void:
	SaveManager.load_game()
	get_tree().change_scene_to_file("res://menu/intro.tscn")


#
func _on_new_game_button_pressed() -> void:
	get_tree().change_scene_to_file("res://menu/intro.tscn")


#
func _on_back_button_pressed() -> void:
		get_tree().change_scene_to_file("res://menu/menu.tscn")


#
func _unhandled_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://menu/menu.tscn")
