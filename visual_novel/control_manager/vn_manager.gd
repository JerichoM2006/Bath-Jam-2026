class_name VNManager
extends Control

@export_group("References")
@export var background_manager: VNBackgroundManager
@export var character_manager: VNCharacterManager
@export var dialogue_manager: VNDialogueManager

@export_group("Script")
@export var vn_script: VNScript

signal script_finished

func _ready() -> void:
	if not vn_script:
		push_warning("WARNING::vn_manager.gd::_ready::No script")
		return
	
	_run_script()

func _run_script():
	for beat in vn_script.beats:
		for cmd in beat.commands:
			cmd.execute(self)
		await dialogue_manager.line_advanced
	script_finished.emit()
