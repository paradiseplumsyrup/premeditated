extends Area2D

@export_subgroup("Branches")
@export var dedicated_branch: Path2D = null #the main path that the items will randomly go to
@export var alternative_branch_nodes: Array[Path2D] = [] #alternative paths that behave similarly to the main one
@export var end_of_game_branch: Path2D = null #the main path this sensor should lead the items when there's only one or two left

@export_subgroup("End-of-Game Sorting")
@export var evil_reroute_branch: Path2D = null #if the item is 'evil', this will lead it to the correct evil end sensor
@export var is_evil_reroute_point: bool = false #if it's a sensor that branches into an evil path or not
@export var reverse_on_evil_reroute: bool = false #if the evil path goes backwards or not

@export_subgroup("Other")
@export var forwards: bool = true
@export var forced_switch: bool = false
@export var first_branch: bool = false
@export var branch_no: int = 0
@export var switch_chance: float = 0.20

func _on_area_entered(area: Area2D) -> void:
	if not area.is_in_group("items") and not area.get_parent() is PathFollow2D:
		return
	if global_position.distance_to(area.global_position) > 40.0:
		return
	#print("Distance: ", global_position.distance_to(area.global_position), " | Sensor: ", global_position, " | Item: ", area.global_position)
	if area.has_meta("last_sensor") and area.get_meta("last_sensor") == self:
		return
	var pathfollow = area.get_parent()
	if not pathfollow is PathFollow2D:
		return
	var current_branch = pathfollow.get_parent()
	var available_branches: Array[Path2D] = []
	if dedicated_branch and dedicated_branch != current_branch:
		available_branches.append(dedicated_branch)
	for branch in alternative_branch_nodes:
		if branch and branch != current_branch:
			available_branches.append(branch)
	if available_branches.is_empty() and not ItemCount.last_item:
		return
	if ItemCount.last_item:
		area.touche_able = false
		area.set_meta("last_sensor", self)
		wrap_it_up(area)
		return
	area.touche_able = true
	if pathfollow.direction == false and first_branch:
		pathfollow.direction = true
	var access_to_path = rand_bool(switch_chance) or forced_switch
	if access_to_path:
		var chosen_branch: Path2D = available_branches.pick_random()
		area.set_meta("last_sensor", self)
		area.switch_path.call_deferred(chosen_branch, int(pathfollow.direction))

func _on_area_exited(area: Area2D) -> void:
	if area.has_meta("last_sensor") and area.get_meta("last_sensor") == self:
		area.remove_meta("last_sensor")

func wrap_it_up(area: Area2D) -> void:
	var pathfollow = area.get_parent()
	pathfollow.speed = 1500
	area.set_meta("last_sensor", self)
	if is_evil_reroute_point and area.is_in_group("evil") and evil_reroute_branch:
		var evil_dir: int = 0 if reverse_on_evil_reroute else 1
		area.switch_path.call_deferred(evil_reroute_branch, evil_dir)
		return
	if end_of_game_branch:
		area.switch_path.call_deferred(end_of_game_branch, 1)

func rand_bool(chance: float = 0.5) -> bool:
	return randf() < chance
