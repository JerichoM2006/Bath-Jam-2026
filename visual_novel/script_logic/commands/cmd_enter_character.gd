@tool
class_name CMDEnterCharacter
extends VNCommand

@export var slot: VNCharacterManager.Slot:
	set(value):
		slot = value
		refresh_label()

@export var tex: Texture2D:
	set(value):
		tex = value
		refresh_label()

func get_label() -> String:
	return "Enter %s: %s" % [VNCharacterManager.Slot.find_key(slot),
			tex.resource_path.get_file() if tex else "none"]

func execute(_vn: VNManager) -> void:
	_vn.character_manager.show_character(slot, tex)
	_vn.character_manager.enter(slot)
