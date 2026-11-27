@tool
class_name CMDChoice
extends VNCommand

@export var choices: Array[VNChoice]:
	set(value):
		choices = value
		refresh_label()

func get_label() -> String:
	var titles: PackedStringArray = []
	for c in choices:
		if c:
			titles.append(c.title)
	return "Choice: %s" % " / ".join(titles)

func execute(_vn: VNManager) -> void:
	for choice in choices:
		_vn.choice_manager.create_choice(choice)
