extends Control

func _ready():
	$MenuContainer/SensitivitySlider.value = SaveManager.mouse_sensitivity / 0.002 * 50
	update_sensitivity_label()


func update_sensitivity_label():
	var value = int($MenuContainer/SensitivitySlider.value)
	$MenuContainer/SensitivityLabel.text = "Mouse Sensitivity: " + str(value) + "%"


func _on_sensitivity_slider_value_changed(value):
	SaveManager.mouse_sensitivity = (value / 50.0) * 0.002
	SaveManager.save_settings()
	update_sensitivity_label()



func _on_back_button_pressed():
	get_parent().get_node("PauseMenu").show()
	queue_free()

func _input(event):
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		get_parent().get_node("PauseMenu").show()
		queue_free()
		get_viewport().set_input_as_handled()
