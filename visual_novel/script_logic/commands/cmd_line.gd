class_name CMDLine
extends VNCommand

@export var speaker: String
@export_multiline var dialogue: String

func execute(_vn: VNManager) -> void:
	_vn.dialogue_manager.show_line(speaker, dialogue)
