class_name CMDChangeBackground
extends VNCommand

@export var tex: Texture2D

func execute(_vn: VNManager) -> void:
	_vn.background_manager.change_background(tex)
