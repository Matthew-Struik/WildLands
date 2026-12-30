extends StaticBody3D

@export var health = 5

func take_damage(amount):
	health -= amount
	print("Tree health: ", health)

	if health <= 0:
		var world = get_tree().current_scene
		var object_id = str(get_meta("world_id", ""))

		if world and object_id != "":
			world.mark_object_destroyed(object_id)

		var hud = get_tree().get_first_node_in_group("hud")

		if hud:
			hud.add_wood(3)

		queue_free()
