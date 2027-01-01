extends Node

var current_world_name: String = ""
var current_save_path: String = ""
var load_on_start: bool = false
var mouse_sensitivity: float = 0.002


func _ready():
	load_settings()


func get_unique_save_path(world_name: String) -> String:
	var safe_name = world_name.strip_edges().replace(" ", "_")
	var save_folder = "user://WorldSaves/"

	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(save_folder)
	)

	var number = 0
	var save_path = save_folder + safe_name + ".json"

	while FileAccess.file_exists(save_path):
		number += 1
		save_path = save_folder + safe_name + "_" + str(number) + ".json"

	return save_path



func save_game():
	var hud = get_tree().get_first_node_in_group("hud")
	var player = get_tree().get_first_node_in_group("player")
	var world = get_tree().current_scene

	var save_data = {
		"wood": 0,
		"stones": 0,
		"hunger": 100.0,
		"player_x": 0.0,
		"player_y": 0.0,
		"player_z": 0.0,
		"world_seed": 0,
		"time_of_day": 8.0,
		"destroyed_objects": []
	}

	if hud:
		save_data["wood"] = hud.wood
		save_data["stones"] = hud.stones

	if player:
		save_data["player_x"] = player.global_position.x
		save_data["player_y"] = player.global_position.y
		save_data["player_z"] = player.global_position.z
		save_data["hunger"] = player.hunger

	if world:
		save_data["world_seed"] = world.world_seed
		save_data["time_of_day"] = world.time_of_day
		save_data["destroyed_objects"] = world.destroyed_world_objects

	if current_save_path == "":
		current_save_path = get_unique_save_path(current_world_name)

	var save_path = current_save_path

	var file = FileAccess.open(save_path, FileAccess.WRITE)

	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()
		print("GAME SAVED!")
	else:
		print("SAVE FAILED!")




func load_game():
	var save_path = current_save_path

	if save_path == "":
		print("NO SAVE FILE SELECTED!")
		return

	if not FileAccess.file_exists(save_path):
		print("NO SAVE FILE FOUND!")
		return

	var file = FileAccess.open(save_path, FileAccess.READ)

	if file == null:
		print("LOAD FAILED!")
		return

	var save_data = JSON.parse_string(file.get_as_text())
	file.close()

	if typeof(save_data) != TYPE_DICTIONARY:
		print("SAVE FILE IS INVALID!")
		return

	var world = get_tree().current_scene

	if world:
		world.destroyed_world_objects = save_data.get("destroyed_objects", [])

		var saved_seed = int(save_data.get("world_seed", 0))
		world.rebuild_world(saved_seed)

		world.time_of_day = float(save_data.get("time_of_day", 8.0))
		world.update_day_night()

	var hud = get_tree().get_first_node_in_group("hud")
	var player = get_tree().get_first_node_in_group("player")

	if hud:
		hud.wood = int(save_data.get("wood", 0))
		hud.stones = int(save_data.get("stones", 0))
		hud.update_hud()

	if player:
		player.global_position = Vector3(
			float(save_data.get("player_x", 0.0)),
			float(save_data.get("player_y", 0.0)),
			float(save_data.get("player_z", 0.0))
		)
		
		var saved_hunger = save_data.get("hunger, 100.0")
		
		if saved_hunger == null:
			saved_hunger = 100.0

		player.hunger = float(saved_hunger)

		if hud:
			hud.update_hunger_bar()

func save_settings():
	var settings = {
		"mouse_sensitivity": mouse_sensitivity
	}

	var file = FileAccess.open("user://settings.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(settings))
	file.close()

	print("Settings saved!")


func load_settings():
	if not FileAccess.file_exists("user://settings.json"):
		return

	var file = FileAccess.open("user://settings.json", FileAccess.READ)
	var settings = JSON.parse_string(file.get_as_text())
	file.close()

	if settings != null:
		mouse_sensitivity = settings.get("mouse_sensitivity", 0.002)

	print("Settings loaded!")
