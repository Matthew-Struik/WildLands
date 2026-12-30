extends Control

var selected_save_file = ""
var selected_world_name = ""


func _ready():
	show_saved_worlds()


func show_saved_worlds():
	var folder = "user://WorldSaves/"

	DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(folder)
	)

	var files = Array(DirAccess.get_files_at(folder))

	files.sort_custom(
		func(a, b):
			return a.nocasecmp_to(b) < 0
	)

	for file_name in files:
		if file_name.ends_with(".json"):
			var world_row = HBoxContainer.new()

			var world_button = Button.new()
			var display_name = file_name.trim_suffix(".json")
			display_name = display_name.replace("_", " ")

			world_button.text = display_name
			world_button.custom_minimum_size = Vector2(220, 50)

			var delete_button = Button.new()
			delete_button.text = "DELETE"
			delete_button.custom_minimum_size = Vector2(80, 50)

			world_row.add_child(world_button)
			world_row.add_child(delete_button)

			$MenuContainer/WorldList.add_child(world_row)

			world_button.pressed.connect(
				func():
					SaveManager.current_save_path = folder + file_name
					SaveManager.current_world_name = display_name
					SaveManager.load_on_start = true
					get_tree().change_scene_to_file("res://Scenes/world.tscn")
			)

			delete_button.pressed.connect(
				_on_delete_pressed.bind(folder + file_name, display_name)
			)


func _on_delete_pressed(file_path, world_name):
	selected_save_file = file_path
	selected_world_name = world_name

	$DeleteConfirmation.dialog_text = "Are you sure you want to delete " + world_name + "?\nThis cannot be undone!"
	$DeleteConfirmation.popup_centered()


func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func _on_delete_confirmation_confirmed():
	var error = DirAccess.remove_absolute(
		ProjectSettings.globalize_path(selected_save_file)
	)

	if error == OK:
		print("WORLD DELETED: ", selected_world_name)

		for child in $MenuContainer/WorldList.get_children():
			child.free()

		show_saved_worlds()

	else:
		print("FAILED TO DELETE WORLD!")

	selected_save_file = ""
	selected_world_name = ""
