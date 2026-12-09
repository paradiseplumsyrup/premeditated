extends Area2D

var total_scored_items: int #in this area

func _on_area_entered(area: Area2D) -> void:
	print("Total scored items in this area: ", str(total_scored_items))
	print("Total incorrectly scored items: ", str(ItemCount.incorrectly_scored_items))
	area.get_parent().queue_free()
	if total_scored_items == ItemCount.total_items - 1:
		ItemCount.last_item = true
