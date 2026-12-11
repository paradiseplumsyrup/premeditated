class_name BranchExit
extends Node

enum EntryMode { START_FORWARDS, END_BACKWARDS, MERGE_CLOSEST }
enum ExitType { NORMAL, LAST_ITEM_GOOD, LAST_ITEM_EVIL }

@export var target_paths: Array[Path2D] = []
@export var entry_mode: EntryMode = EntryMode.START_FORWARDS
@export var exit_type: ExitType = ExitType.NORMAL
@export_range(0.0, 1.0, 0.05) var chance: float = 0.25

func get_random_target() -> Path2D:
	var valid_paths := target_paths.filter(func(p): return p != null)
	if valid_paths.is_empty():
		return null
	return valid_paths.pick_random()
