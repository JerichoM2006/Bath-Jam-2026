@tool
class_name VNCommand
extends Resource

# Override in each command to describe itself in the Inspector.
func get_label() -> String:
	return ""

# Call from setters in each command.
func refresh_label() -> void:
	var text := get_label()
	resource_name = text if text != "" else resource_name
	emit_changed()

func execute(_vn: VNManager) -> void:
	push_warning("WARNING::vn_command.gd::execute::Not implemented")
