extends Area2D

signal go_backwards
signal go_forwards

var features = [
	"red",
	"green"
]

var touche_able = false

var personal_feature: String = "":
	set(value):
		personal_feature = value
		if is_node_ready():
			check_feature()

func _ready() -> void:
	if personal_feature == "":
		personal_feature = ["red", "green"].pick_random()
	check_feature()

func check_feature() -> void:
	match personal_feature:
		"red":
			$Sprite2D.modulate = Color.RED
			add_to_group("evil")
			$Sprite2D.texture = load("res://temp/img/powerupRed.png")
		"green":
			$Sprite2D.modulate = Color.GREEN
			add_to_group("good")
			$Sprite2D.texture = load("res://temp/img/powerupGreen.png")
		_:
			pass

func set_modulate_intensity(base_color: Color, intensity: float) -> void:
	var linear := base_color.srgb_to_linear()
	linear.r *= intensity
	linear.g *= intensity
	linear.b *= intensity
	$Sprite2D.modulate = linear.linear_to_srgb()

func _on_mouse_entered() -> void:
	if touche_able:
		$"..".speed = 100
		set_modulate_intensity(Color.WHITE,1.5)
		$Timer.start()

func _on_mouse_exited() -> void:
	if touche_able:
		set_modulate_intensity(Color.WHITE,1.0)
		$"..".speed = 250

func switch_path(branch: Path2D, new_direction: int = -1) -> void:
	var follower: PathFollow2D = get_parent()
	if branch == null or not follower is PathFollow2D or follower.get_parent() == branch:
		return
	var world_pos: Vector2 = global_position
	var local_pos: Vector2 = branch.to_local(world_pos)
	var max_len: float = branch.curve.get_baked_length()
	var offset: float = branch.curve.get_closest_offset(local_pos)
	follower.progress = offset
	if not follower.loop:
		if offset < max_len * 0.2:
			follower.direction = true
		elif offset > max_len * 0.8:
			follower.direction = false
		elif new_direction != -1:
			follower.direction = bool(new_direction)
	follower.reparent(branch, false)
	follower.progress = offset

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if touche_able:
				if get_parent().direction:
					emit_signal("go_backwards")
					touch_cooldown()
				else:
					emit_signal("go_forwards")
					touch_cooldown()

func touch_cooldown():
	touche_able = false
	$"..".speed = 250
	if not ItemCount.last_item:
		set_modulate_intensity(Color.WHITE,1.0)
		print("Item can't be touched for now.")
		await get_tree().create_timer(5.0).timeout
		touche_able = true
		print("Item can be touched again.")

func _on_timer_timeout() -> void:
	if touche_able:
		$"..".speed = 50
		_on_mouse_exited()
