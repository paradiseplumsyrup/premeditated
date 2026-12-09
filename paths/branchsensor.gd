extends Area2D

@export var dedicated_branch : Node = null
#for dynamic map making, add array of nodes for different branches, a branch for default when game is over, and add all of that to the code below somehow
@export var forwards : bool = true
@export var forced_switch = false
@export var first_branch = false
@export var last_branch = false
@export var branch_no: int = 0

func _on_area_entered(area: Area2D) -> void:
	if area.get_parent().get_parent() == dedicated_branch and not ItemCount.last_item:
		return
	if ItemCount.last_item:
		area.touche_able = false
		wrap_it_up(area)
	else:
		area.touche_able = true
		var access_to_path = rand_bool(0.20)
		if forced_switch and not access_to_path:
			access_to_path = true
		if access_to_path and forwards:
			area.switch_path(dedicated_branch, area.global_position)
		if area.get_parent().direction == false:
			if first_branch:
				area.get_parent().direction = true

func wrap_it_up(area):
	var pathfollow = area.get_parent()
	pathfollow.speed = 1500
	match branch_no:
		0, 1, 2, 3:
			area.switch_path($"../../defaultpath", area.global_position)
			pathfollow.direction = true
		4:
			if area.is_in_group("evil"):
				area.switch_path($"../../branch2", area.global_position)
				pathfollow.direction = false
			elif area.is_in_group("good"):
				area.switch_path($"../../defaultpath", area.global_position)
				pathfollow.direction = true
		5:
			if area.is_in_group("evil"):
				area.switch_path($"../../badpath", area.global_position)
				pathfollow.direction = true
			elif area.is_in_group("good"):
				area.switch_path($"../../defaultpath", area.global_position)
				pathfollow.direction = true

func rand_bool(chance: float = 0.5) -> bool:
	return randf() < chance
