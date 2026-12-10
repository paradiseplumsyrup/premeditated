@tool
extends Path2D

@export var line_width: float = 6.0:
	set(val):
		line_width = val
		_update_line()

@export var line_color: Color = Color.WHITE:
	set(val):
		line_color = val
		_update_line()

func _ready() -> void:
	_connect_curve_signal()
	_update_line()

func _set(property: StringName, value: Variant) -> bool:
	if property == &"curve":
		call_deferred("_on_curve_assigned")
	return false

func _on_curve_assigned() -> void:
	_connect_curve_signal()
	_update_line()

func _connect_curve_signal() -> void:
	if curve and not curve.changed.is_connected(_update_line):
		curve.changed.connect(_update_line)

func _update_line() -> void:
	var line := get_node_or_null("PathLine") as Line2D
	if not line:
		line = Line2D.new()
		line.name = "PathLine"
		line.z_index = -1
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		add_child(line)
	if curve:
		line.points = curve.get_baked_points()
	else:
		line.clear_points()
	line.width = line_width
	line.default_color = line_color
