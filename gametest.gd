extends Node2D

const ITEM_TO_MOVE: PackedScene = preload("res://pathfollow.tscn")
@export var how_many_items: int = 0
@export var spawn_interval: float = 0.4

func _ready() -> void:
	ItemCount.total_items = how_many_items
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
		$defaultpath.add_child(moving_item)
		moving_item.get_node("item").personal_feature = feature
		await get_tree().create_timer(spawn_interval).timeout
