class_name OptionsManager
extends Control

@export_group("References")
@export var main_options: Control
@export var fighting_options: Control
@export var typing_label: TypingLabel
@export var enemy: Enemy

signal on_player_attack(type: OptionAttack, target: Enemy)

var _current_attack: OptionAttack

func _ready() -> void:
	_on_back_pressed()
	_current_attack = null

func enemy_turn() -> void:
	main_options.visible = false
	fighting_options.visible = false
	typing_label.visible = true
	typing_label.type_text("Their turn...")

func _on_back_pressed() -> void:
	main_options.visible = true
	fighting_options.visible = false
	typing_label.visible = false

func _on_attack_pressed() -> void:
	main_options.visible = false
	fighting_options.visible = true
	typing_label.visible = false

func _on_preparing_attack(type: OptionAttack) -> void:
	main_options.visible = false
	fighting_options.visible = false
	typing_label.visible = true
	on_player_attack.emit(type, enemy)

func _preparing_other(type: OptionAttack) -> void:
	main_options.visible = false
	fighting_options.visible = false
	typing_label.visible = true
	on_player_attack.emit(type, null)
