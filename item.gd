extends Area2D

signal go_backwards
signal go_forwards

var features = [
	"red",
	"green"
]

var touche_able = false
var _last_switch_msec: int = 0

var personal_feature: String = "":
	set(value):
		personal_feature = value
		if is_node_ready():
			check_feature()

func _ready() -> void:
	# Fallback in case you place an item manually in the editor without setting it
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

func switch_path(branch: Path2D, world_pos: Vector2) -> void:
	if branch == null:
		return
	var follower: PathFollow2D = get_parent()
	if follower.get_parent() == branch:
		return
	if Time.get_ticks_msec() - _last_switch_msec < 100:
		return
	_last_switch_msec = Time.get_ticks_msec()
	_deferred_switch_path.call_deferred(branch, world_pos)

func _deferred_switch_path(branch: Path2D, world_pos: Vector2) -> void:
	var follower: PathFollow2D = get_parent()
	if follower.get_parent() == branch:
		return
	follower.reparent(branch)
	var local_pos: Vector2 = branch.to_local(world_pos)
	var max_len: float = branch.curve.get_baked_length()
	var offset: float = branch.curve.get_closest_offset(local_pos)
	follower.progress = clampf(offset, 2.0, maxf(2.0, max_len - 2.0))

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
