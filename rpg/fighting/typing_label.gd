class_name TypingLabel
extends Label

signal typing_started
signal character_typed(character: String)
signal typing_finished

@export var typing_delay: float = 0.05

var is_typing: bool = false

var _typing_id: int = 0

func type_text(new_text: String, delay: float = -1.0) -> void:
	if not is_inside_tree():
		return
	
	_typing_id += 1
	var my_id := _typing_id

	text = new_text
	visible_characters = 0
	is_typing = true
	typing_started.emit()

	for i in text.length():
		visible_characters = i + 1
		character_typed.emit(text[i])

		if i < text.length() - 1:
			var wait := typing_delay if delay < 0.0 else delay
			if is_inside_tree():
				await get_tree().create_timer(wait).timeout
			if my_id != _typing_id:
				return

	_finish()


func skip_typing() -> void:
	if not is_typing:
		return
	_typing_id += 1
	_finish()

func clear_text() -> void:
	_typing_id += 1
	is_typing = false
	text = ""
	visible_characters = -1

func _finish() -> void:
	is_typing = false
	visible_characters = -1
	typing_finished.emit()
