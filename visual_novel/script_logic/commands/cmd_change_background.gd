@tool
class_name CMDChangeBackground
extends VNCommand

@export var tex: Texture2D:
	set(value):
		tex = value
		refresh_label()

func get_label() -> String:
	return "Background: %s" % (tex.resource_path.get_file() if tex else "none")

func execute(_vn: VNManager) -> void:
	_vn.background_manager.change_background(tex)
