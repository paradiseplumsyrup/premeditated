extends Node2D

const ITEM_TO_MOVE: PackedScene = preload("res://pathfollow.tscn")
@export var how_many_items: int = 0
@export var spawn_interval: float = 0.4
@export var default_path: Path2D

func _ready() -> void:
	for path in find_children("*", "Path2D", true, false):
		if path.curve and path.position != Vector2.ZERO:
			path.curve = path.curve.duplicate()
			var offset: Vector2 = path.position
			for i in range(path.curve.point_count):
				path.curve.set_point_position(i, path.curve.get_point_position(i) + offset)
			path.position = Vector2.ZERO
	ItemCount.total_items = how_many_items
	ItemCount.connect_score_signals()
	spawn_item(how_many_items)

func spawn_item(amount: int) -> void:
	var feature_queue: Array[String] = []
	var half_count: int = amount / 2
	for i in half_count:
		feature_queue.append("red")
		feature_queue.append("green")
	if amount % 2 != 0:
		feature_queue.append(["red", "green"].pick_random())
	feature_queue.shuffle()
	for feature in feature_queue:
		var moving_item = ITEM_TO_MOVE.instantiate()
		default_path.add_child(moving_item)
		moving_item.get_node("item").personal_feature = feature
		await get_tree().create_timer(spawn_interval).timeout
