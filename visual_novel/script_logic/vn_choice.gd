@tool
class_name VNChoice
extends Resource

@export var title: String:
	set(value):
		title = value
		resource_name = value
		emit_changed()

@export var next: VNScript
