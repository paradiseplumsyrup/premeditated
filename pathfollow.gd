extends PathFollow2D

@export var direction = true #true = forwards, false = backwards

@export var speed: float = 400.0

func _physics_process(delta: float) -> void:
	if direction:
		progress += speed * delta
		if not loop and progress_ratio >= 1.0 and not get_parent().is_in_group("end_areas"):
			direction = false
	else:
		progress -= speed * delta
		if not loop and progress_ratio <= 0.0 and not get_parent().is_in_group("end_areas"):
			direction = true

func _on_item_go_backwards() -> void:
	direction = false

func _on_item_go_forwards() -> void:
	direction = true
