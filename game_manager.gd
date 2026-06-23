extends Node

var mark_target: Node2D = null 

func apply_mark(target: Node2D):
	if mark_target and is_instance_valid(mark_target):
		mark_target.remove_mark()
		
	mark_target = target
	target.apply_mark()
