extends Control

var wood = 0
var stones = 0

func _ready():
	hide()

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_I:
			visible = not visible
			
			if visible:
				update_inventory()
			
			print("Inventory toggled!")

func update_inventory():
	var hud = get_tree().get_first_node_in_group("hud")

	if hud:
		$WoodAmount.text = "Wood: " + str(hud.wood)
		$StoneAmount.text = "Stones: " + str(hud.stones)
		
