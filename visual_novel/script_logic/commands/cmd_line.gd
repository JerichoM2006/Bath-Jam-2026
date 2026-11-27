@tool
class_name CMDLine
extends VNCommand

@export var speaker: String:
	set(value):
		speaker = value
		refresh_label()

@export_multiline var dialogue: String:
	set(value):
		dialogue = value
		refresh_label()

func get_label() -> String:
	var text := dialogue.left(40).replace("\n", " ")
	return "%s: %s" % [speaker, text] if speaker != "" else text

func execute(_vn: VNManager) -> void:
	_vn.dialogue_manager.show_line(speaker, dialogue)
