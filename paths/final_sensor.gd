extends Area2D

@export var correct_type: String
@export var wrong_type: String

@export var sprite: Texture2D

signal scored

func _ready() -> void:
	if sprite:
		$Sprite2D.texture = sprite

func _on_area_entered(area: Area2D) -> void:
	if not area.is_in_group("detectable_items"):
		return
	match correct_type:
		"good":
			good_sensor(area)
		"evil":
			evil_sensor(area)
	ItemCount.overall_scored_items += 1
	if ItemCount.overall_scored_items == ItemCount.total_items - 1 and not ItemCount.last_item:
		ItemCount.last_item = true
		for item in get_tree().get_nodes_in_group("detectable_items"):
			item.get_parent().speed = 1000
	emit_signal("scored")
	area.get_parent().queue_free()

func evil_sensor(area) -> void:
	if area.is_in_group("evil"):
		ItemCount.scored_good_items += 1
	elif area.is_in_group("good"):
		ItemCount.incorrectly_scored_items += 1

func good_sensor(area) -> void:
	if area.is_in_group("good"):
		ItemCount.scored_good_items += 1
	elif area.is_in_group("evil"):
		ItemCount.incorrectly_scored_items += 1
