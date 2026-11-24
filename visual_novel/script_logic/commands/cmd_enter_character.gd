class_name CMDEnterCharacter
extends VNCommand

@export var slot: VNCharacterManager.Slot
@export var tex: Texture2D

func execute(_vn: VNManager) -> void:
	_vn.character_manager.show_character(slot, tex)
	_vn.character_manager.enter(slot)
