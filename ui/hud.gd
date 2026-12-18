# hud.gd
extends Control


#
@onready var life_label = $HBoxContainer/LifeCounter/LifeLabel
@onready var health_bar: TextureProgressBar = $BatteryMarginContainer/NinePatchRect/HealthBar


#
func _ready():
	GameState.lives_changed.connect(update_lives)
	GameState.health_changed.connect(update_health)
	update_lives(GameState.lives)
	update_health(GameState.health)


#
func update_lives(value):
	life_label.text = "X" + str(value)


#
func update_health(value):
	health_bar.value = value
