# save_manager.gd
extends Node

const SLOT_COUNT := 3

var current_slot := 1
var data := {}  # whatever you want persisted goes in here

func _path(slot: int) -> String:
	return "user://save_%d.json" % slot

func has_save(slot: int) -> bool:
	return FileAccess.file_exists(_path(slot))

func save_game(slot: int) -> void:
	data["timestamp"] = Time.get_datetime_string_from_system(false, true)
	var f := FileAccess.open(_path(slot), FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	current_slot = slot

func load_game(slot: int) -> bool:
	if not has_save(slot):
		return false
	var f := FileAccess.open(_path(slot), FileAccess.READ)
	var parsed = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		data = parsed
		current_slot = slot
		return true
	return false

func delete_save(slot: int) -> void:
	if has_save(slot):
		DirAccess.remove_absolute(_path(slot))

func slot_label(slot: int) -> String:
	if not has_save(slot):
		return "Slot %d - Empty" % slot
	var f := FileAccess.open(_path(slot), FileAccess.READ)
	var parsed = JSON.parse_string(f.get_as_text())
	var stamp: String = parsed.get("timestamp", "") if parsed is Dictionary else ""
	return "Slot %d - %s" % [slot, stamp]
