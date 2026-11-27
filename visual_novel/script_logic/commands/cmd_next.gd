@tool
class_name CMDNext
extends VNCommand

@export var vn_script: VNScript:
	set(value):
		vn_script = value
		refresh_label()

func get_label() -> String:
	return "Next: %s" % (vn_script.resource_path.get_file() if vn_script else "none")

func execute(_vn: VNManager) -> void:
	_vn.new_script(vn_script)
