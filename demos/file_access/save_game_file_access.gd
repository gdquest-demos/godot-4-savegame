## This version of the demo uses FileAccess.store_var() and get_var() for saving and loading.
class_name SaveGameFileAccess
extends RefCounted

const SAVE_GAME_PATH := "user://save.dat"

var version := 1

var character := Character.new()
var inventory := Inventory.new()

var global_position := Vector2.ZERO


func save_exists() -> bool:
	return FileAccess.file_exists(SAVE_GAME_PATH)


func write_savegame() -> void:
	var file := FileAccess.open(SAVE_GAME_PATH, FileAccess.WRITE)
	if not file:
		printerr("Could not open the file %s. Aborting save operation. Error code: %s" % [SAVE_GAME_PATH, FileAccess.get_open_error()])
		return

	# We need to convert the data to be compatible with FileAccess's get_var().
	# It supports Godot variant types like Vector2 or Color, but it does not
	# support objects by default. So we convert our objects to dictionaries.
	var inventory_data: Array[Dictionary] = []
	for item_stack in inventory.items:
		inventory_data.append(
			{
				"unique_id": item_stack.unique_id,
				"amount": item_stack.amount,
			},
		)
	var data := {
		"version": version,
		"global_position": global_position,
		"player": {
			"display_name": character.display_name,
			"run_speed": character.run_speed,
			"level": character.level,
			"experience": character.experience,
			"strength": character.strength,
			"endurance": character.endurance,
			"intelligence": character.intelligence,
		},
		"inventory": inventory_data,
	}

	file.store_var(data)
	file.close()


func load_savegame() -> void:
	var file := FileAccess.open(SAVE_GAME_PATH, FileAccess.READ)
	if not file:
		printerr("Could not open the file %s. Aborting load operation. Error code: %s" % [SAVE_GAME_PATH, FileAccess.get_open_error()])
		return

	var data: Dictionary = file.get_var()
	file.close()

	global_position = data.global_position

	character = Character.new()
	character.display_name = data.player.display_name
	character.run_speed = data.player.run_speed
	character.level = data.player.level
	character.experience = data.player.experience
	character.strength = data.player.strength
	character.endurance = data.player.endurance
	character.intelligence = data.player.intelligence

	inventory = Inventory.new()
	var inventory_data: Array[Dictionary] = data.inventory
	for item_data in inventory_data:
		var item_stack := ItemStack.new(item_data.get("unique_id", ""), item_data.get("amount", 1))
		inventory.items.append(item_stack)
