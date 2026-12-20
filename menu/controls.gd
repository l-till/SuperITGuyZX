# controls.gd
extends Control

func _ready() -> void:
	$CenterContainer/Menu/ReturnButton.grab_focus()


func _on_return_button_pressed() -> void:
	get_tree().change_scene_to_file("res://menu/menu.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://menu/menu.tscn")
