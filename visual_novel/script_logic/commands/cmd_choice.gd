class_name CMDChoice
extends VNCommand

@export var choices: Array[VNChoice]

func execute(_vn: VNManager) -> void:
	for choice in choices:
		_vn.choice_manager.create_choice(choice)
