class_name CMDHideCharacter
extends VNCommand

@export var slot: VNCharacterManager.Slot

func execute(_vn: VNManager) -> void:
	_vn.character_manager.exit(slot)
