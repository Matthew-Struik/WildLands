extends Control

func _ready():
	hide()

func _input(event):
	if event.is_action_pressed("ui_cancel") and not event.is_echo():

		# Don't let the pause menu react while Settings is open
		if get_child_count() > 0 and get_child(0).name == "SettingsInWorld":
			return

		if get_tree().paused:
			resume_game()
		else:
			pause_game()

func pause_game():
	get_tree().paused = true
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func resume_game():
	get_tree().paused = false
	hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_resume_button_pressed():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	resume_game()


func _on_save_quit_button_pressed() -> void:
	SaveManager.save_game()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")


func _on_settingsbutton_pressed() -> void:
	var settings_scene = load("res://Scenes/settings_in_world.tscn")
	var settings_instance = settings_scene.instantiate()

	settings_instance.name = "SettingsWindow"
	settings_instance.process_mode = Node.PROCESS_MODE_ALWAYS

	get_parent().add_child(settings_instance)
	hide()
