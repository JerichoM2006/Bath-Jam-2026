class_name FightingManager
extends Control

@export_group("References")
@export var enemy_manager: EnemyManager
@export var options_manager: OptionsManager

@export_group("Testing")
@export var enemy_resources: Array[EnemyResource]

func _ready() -> void:
	for enemy in enemy_resources:
		enemy_manager.add_enemy(enemy)
	
	for enemy in enemy_manager.enemies:
		enemy.enemy_clicked.connect(options_manager.enemy_clicked)
