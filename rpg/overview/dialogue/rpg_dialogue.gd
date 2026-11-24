class_name RPGDialogue
extends Control

@export_group("References")
@export var sprite_manager: VNCharacterManager
@export var dialogue_manager: VNDialogueManager

@export_group("Script")
@export var rpg_script: Array[DialogueResource]

signal dialogue_finished

func _ready() -> void:
	_run_script()

func _run_script() -> void:
	for dialogue in rpg_script:
		if sprite_manager.character_left.texture != dialogue.sprite:
			sprite_manager.show_character(sprite_manager.Slot.LEFT, dialogue.sprite)
			sprite_manager.enter(sprite_manager.Slot.LEFT)
		
		dialogue_manager.show_line(dialogue.name, dialogue.dialgoue)
		await dialogue_manager.line_advanced
	
	dialogue_finished.emit()
