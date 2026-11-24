class_name CMDNext
extends VNCommand

@export var vn_script: VNScript

func execute(_vn: VNManager) -> void:
	_vn.new_script(vn_script)
