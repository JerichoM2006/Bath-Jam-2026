@tool
class_name VNBeat
extends Resource

@export var commands: Array[VNCommand] = []:
	set(value):
		for c in commands:
			if c and c.changed.is_connected(refresh_label):
				c.changed.disconnect(refresh_label)
		commands = value
		for c in commands:
			if c and not c.changed.is_connected(refresh_label):
				c.changed.connect(refresh_label)
		refresh_label()

func refresh_label() -> void:
	var summary := ""
	for c in commands:
		if c:
			summary = c.resource_name if c.resource_name != "" else c.get_class()
			break
	resource_name = "[%d] %s" % [commands.size(), summary]
	emit_changed()
