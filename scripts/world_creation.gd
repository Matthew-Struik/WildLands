extends Control

func _ready():
	$MenuContainer/WorldNameInput.grab_focus()


func _on_create_button_pressed():
	var world_name = $MenuContainer/WorldNameInput.text.strip_edges()

	if world_name == "":
		print("Please enter a world name!")
		return

	SaveManager.current_world_name = world_name
	SaveManager.current_save_path = ""

	get_tree().change_scene_to_file("res://Scenes/world.tscn")


func _on_back_button_pressed():
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
