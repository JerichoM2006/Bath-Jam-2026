class_name AttackButton
extends Button

@export var attack_resource: OptionAttack

signal attack_pressed(attack: OptionAttack)

func _ready() -> void:
	pressed.connect(func(): attack_pressed.emit(attack_resource))
