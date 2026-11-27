@tool
class_name CMDHideCharacter
extends VNCommand

@export var slot: VNCharacterManager.Slot:
	set(value):
		slot = value
		refresh_label()

func get_label() -> String:
	return "Hide %s" % VNCharacterManager.Slot.find_key(slot)

func execute(_vn: VNManager) -> void:
	_vn.character_manager.exit(slot)
