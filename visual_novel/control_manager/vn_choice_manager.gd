class_name VNChoiceManager
extends Control

@export_group("References")
@export var choice_box: VBoxContainer
@export var choice_scene: PackedScene

signal choice_chosen(script: VNScript)

var choices: Array[Choice] = []

func create_choice(choice: VNChoice) -> void:
	var instance: Choice = choice_scene.instantiate()
	instance.button.text = choice.title
	instance.button.pressed.connect(func(): choice_chosen.emit(choice.next))
	
	choice_box.add_child(instance)
	choices.append(instance)

func clear_choices() -> void:
	for choice in choices:
		choice.queue_free()
