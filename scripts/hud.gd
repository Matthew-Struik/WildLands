extends CanvasLayer

var wood = 0
var stones = 0

@onready var wood_label = $WoodLabel
@onready var stone_label = $StoneLabel
@onready var health_bar = $VBoxContainer/HealthBar
@onready var hunger_bar = $VBoxContainer/HungerBar

func _ready():
	update_hud()
	$WorldNameLabel.text = SaveManager.current_world_name

func add_wood(amount):
	wood += amount
	update_hud()

func add_stone(amount):
	stones += amount
	update_hud()

func update_hud():
	wood_label.text = "Wood: " + str(wood)
	stone_label.text = "Stones: " + str(stones)

func update_health_bar():
	var player = get_tree().get_first_node_in_group("player")

	if player:
		health_bar.value = player.health

func update_hunger_bar():
	var player = get_tree().get_first_node_in_group("player")

	if player:
		hunger_bar.value = player.hunger
		hunger_bar.get_node("Label").text = "FOOD"
