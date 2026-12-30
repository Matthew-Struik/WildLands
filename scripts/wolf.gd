extends CharacterBody3D

@export var speed: float = 3.5
@export var run_speed: float = 5.5
@export var detection_distance: float = 25.0
@export var attack_distance: float = 1.8

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var player: Node3D

@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready():
	player = get_tree().get_first_node_in_group("player")
	play_animation("idle")


func _physics_process(delta):
	# Find the player if necessary.
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")

		if player == null:
			velocity.x = 0.0
			velocity.z = 0.0
			apply_gravity(delta)
			move_and_slide()
			play_animation("idle")
			return

	# Gravity.
	apply_gravity(delta)

	# Find the player.
	var direction = player.global_position - global_position
	direction.y = 0.0

	var distance = direction.length()

	# Attack when close.
	if distance <= attack_distance:
		velocity.x = 0.0
		velocity.z = 0.0

		look_at(
			Vector3(
				player.global_position.x,
				global_position.y,
				player.global_position.z
			),
			Vector3.UP
		)

		if animation_player.current_animation != "bite" or not animation_player.is_playing():
			play_animation("bite")

	# Chase the player.
	elif distance < detection_distance:
		direction = direction.normalized()

		var current_speed = speed
		var animation_name = "walk"

		if distance > 10.0:
			current_speed = run_speed
			animation_name = "run"

		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed

		look_at(
			Vector3(
				player.global_position.x,
				global_position.y,
				player.global_position.z
			),
			Vector3.UP
		)

		play_animation(animation_name)

	# Player is too far away.
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)
		velocity.z = move_toward(velocity.z, 0.0, speed)

		play_animation("idle")

	move_and_slide()


func apply_gravity(delta):
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0


func play_animation(animation_name: String):
	if animation_player == null:
		return

	if animation_player.has_animation(animation_name):
		if animation_player.current_animation != animation_name or not animation_player.is_playing():
			animation_player.play(animation_name)
	else:
		print("Missing wolf animation: ", animation_name)
