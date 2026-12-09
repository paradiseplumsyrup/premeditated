extends PathFollow2D

@export var direction = true #true = forwards, false = backwards

@export var speed: float = 400.0

func _physics_process(delta: float) -> void:
	if not loop and progress_ratio >= 1.0 and get_parent().name == "branch2":
		direction = false
	if direction:
		progress += speed * delta
	else:
		progress -= speed * delta

func _on_item_go_backwards() -> void:
	direction = false

func _on_item_go_forwards() -> void:
	direction = true
