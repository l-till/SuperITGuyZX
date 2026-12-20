# hud.gd
extends Control


#
@onready var life_label = $HBoxContainer/LifeCounter/LifeLabel
@onready var chip_label = $HBoxContainer/ChipCounter/ChipLabel
@onready var health_bar: TextureProgressBar = $BatteryMarginContainer/NinePatchRect/HealthBar


#
func _ready():
	GameState.lives_changed.connect(update_lives)
	GameState.health_changed.connect(update_health)
	GameState.chips_changed.connect(update_chips)
	update_lives(GameState.lives)
	update_health(GameState.health)
	update_chips(GameState.chips)


#
func update_lives(value):
	life_label.text = "X" + str(value)


#
func update_chips(value):
	chip_label.text = "X" + str(value)


#
func update_health(value):
	health_bar.value = value
