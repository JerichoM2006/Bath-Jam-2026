class_name RPGDialogue
extends CanvasLayer

@export_group("References")
@export var sprite_manager: VNCharacterManager
@export var dialogue_manager: VNDialogueManager
@export var audio: AudioStreamPlayer

@export_group("Script")
@export var rpg_script: Array[DialogueResource]

signal dialogue_finished

func _ready() -> void:
	_run_script()

func _run_script() -> void:
	get_tree().paused = true
	
	for dialogue in rpg_script:
		if dialogue.audio:
			audio.stream = dialogue.audio
			audio.play()
		
		if sprite_manager.character_left.texture != dialogue.sprite:
			sprite_manager.show_character(sprite_manager.Slot.LEFT, dialogue.sprite)
			sprite_manager.enter(sprite_manager.Slot.LEFT)
		
		dialogue_manager.show_line(dialogue.name, dialogue.dialgoue)
		await dialogue_manager.line_advanced
	
	get_tree().paused = false
	dialogue_finished.emit()
	queue_free()
