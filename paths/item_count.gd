extends Node

var total_items: int
var scored_good_items: int
var scored_evil_items: int
var overall_scored_items: int
var incorrectly_scored_items: int

var last_item = false

func connect_score_signals() -> void:
	for i in get_tree().get_nodes_in_group("end_areas"):
		if i.has_signal("scored"):
			i.scored.connect(track_score)
		else:
			push_warning("Node in 'end_areas' is missing 'scored' signal: ", i.get_path())

func track_score() -> void:
	if overall_scored_items < total_items:
		print("Game is ongoing. Total scored items in this area: ", str(overall_scored_items), ". Total incorrectly scored items: ", str(incorrectly_scored_items), ".")
		print("There are still ", str(total_items - overall_scored_items), " items left before the level ends.")
	elif overall_scored_items == total_items:
		print("Level has finished. Total correctly scored items: ", str(total_items - incorrectly_scored_items), ". Total incorrectly scored items: ", str(incorrectly_scored_items), ".")
		var final_score = scored_good_items + scored_evil_items
		if final_score < incorrectly_scored_items:
			print("You lost! Too many incorrectly scored items.")
		elif final_score >= incorrectly_scored_items:
			print("You win! I think?")
