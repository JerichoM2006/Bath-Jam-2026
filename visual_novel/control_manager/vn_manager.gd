class_name VNManager
extends CanvasLayer

@export_group("References")
@export var background_manager: VNBackgroundManager
@export var character_manager: VNCharacterManager
@export var choice_manager: VNChoiceManager
@export var dialogue_manager: VNDialogueManager
@export var music: AudioStream

@export_group("Script")
@export var vn_script: VNScript

signal script_finished(current_script: VNScript)

var _script_id: int = 0

func _ready() -> void:
	choice_manager.choice_chosen.connect(new_script)
	MusicManager.play_music(music)
	
	if not vn_script:
		push_warning("WARNING::vn_manager.gd::_ready::No script")
		return
	
	_run_script()

func new_script(new: VNScript) -> void:
	choice_manager.clear_choices()
	vn_script = new
	_run_script()

func _run_script() -> void:
	_script_id += 1
	var current_script_id: int = _script_id
	
	for beat in vn_script.beats:
		for cmd in beat.commands:
			cmd.execute(self)
		await dialogue_manager.line_advanced
		if current_script_id != _script_id:
			return
	
	if vn_script.next_scene != "":
		TransitionManager.change_scene(vn_script.next_scene)
	script_finished.emit(vn_script)
