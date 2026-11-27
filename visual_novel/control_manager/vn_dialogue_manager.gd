class_name VNDialogueManager
extends Control

@export var typing_delay: float = 0.02
@export var name_label: RichTextLabel
@export var name_plate: Control
@export var dialogue_label: RichTextLabel

signal line_finished
signal line_advanced

var _is_typing := false
var _type_id := 0   

func show_line(speaker: String, text: String) -> void:
	name_plate.visible = speaker != ""
	
	name_label.text = "[b]%s[/b]" % speaker
	
	dialogue_label.text = text
	dialogue_label.visible_characters = 0
	_is_typing = true
	
	_type_id += 1
	_type_text(_type_id)

func _type_text(id: int) -> void:
	var total := dialogue_label.get_total_character_count()
	for i in range(1, total + 1):
		await get_tree().create_timer(typing_delay).timeout
		# Stop if skipped or a new line has started
		if id != _type_id or not _is_typing:
			return
		dialogue_label.visible_characters = i
	_finish_typing()

func _finish_typing() -> void:
	if not _is_typing:
		return
	_is_typing = false
	dialogue_label.visible_characters = -1
	line_finished.emit()    

func _unhandled_input(event: InputEvent) -> void:
	print(event)
	if not event.is_action_pressed("vn_advance"):
		return
	get_viewport().set_input_as_handled()

	if _is_typing:
		_finish_typing()
	else:
		line_advanced.emit()
