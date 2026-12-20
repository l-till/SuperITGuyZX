# pause_menu.gd
extends Control


func _ready() -> void:
	visible = false


#
func resume():
	get_tree().paused = false
	visible = false


#
func pause():
	get_tree().paused = true
	visible = true
	$PanelContainer/VBoxContainer/ResumeButton.grab_focus()


#
func test_esc():
	if Input.is_action_just_pressed("start") and !get_tree().paused:
		pause()
	elif Input.is_action_just_pressed("start") and get_tree().paused:
		resume()


#
func _on_resume_button_pressed() -> void:
	resume()


#
func _on_save_button_pressed() -> void:
	SaveManager.save_game()


#
func _on_quit_button_pressed() -> void:
	get_tree().quit()


#
func _process(delta: float) -> void:
	test_esc()
