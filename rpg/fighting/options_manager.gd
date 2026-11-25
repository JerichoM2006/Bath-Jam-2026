class_name OptionsManager
extends Control

@export_group("References")
@export var main_options: Control
@export var fighting_options: Control
@export var typing_label: TypingLabel

enum ATTACK_TYPES {NONE, SOFT, NORMAL, RECKLESS}

signal on_player_attack(type: ATTACK_TYPES, target: Enemy)

var _current_attack: ATTACK_TYPES

func _ready() -> void:
	_on_back_pressed()
	_current_attack = ATTACK_TYPES.NONE

func enemy_clicked(enemy: Enemy) -> void:
	if _current_attack == ATTACK_TYPES.NONE:
		return
	
	on_player_attack.emit(_current_attack, enemy)
	_current_attack = ATTACK_TYPES.NONE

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

func _on_preparing_attack(type: ATTACK_TYPES) -> void:
	main_options.visible = false
	fighting_options.visible = false
	typing_label.visible = true
	typing_label.type_text("Pick a target...")
	_current_attack = type
