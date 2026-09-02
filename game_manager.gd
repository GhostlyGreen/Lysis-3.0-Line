extends Node

var mark_target: Node = null

func apply_mark(target: Node) -> void:
	if mark_target and is_instance_valid(mark_target):
		if mark_target.has_method("remove_mark"):
			mark_target.remove_mark()

	mark_target = target

	if target.has_method("apply_mark"):
		target.apply_mark()
