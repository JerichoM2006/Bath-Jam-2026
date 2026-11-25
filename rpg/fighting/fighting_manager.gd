class_name FightingManager
extends Control

@export_group("References")
@export var enemy_manager: EnemyManager
@export var options_manager: OptionsManager
@export var stats_manager: StatsManager

@export_group("Parameters")

@export_group("Testing")
@export var enemy_resources: Array[EnemyResource]

func _ready() -> void:
	for enemy in enemy_resources:
		enemy_manager.add_enemy(enemy)
	
	for enemy in enemy_manager.enemies:
		enemy.enemy_clicked.connect(options_manager.enemy_clicked)

func _on_options_panel_on_player_attack(type: OptionAttack, target: Enemy) -> void:
	if target != null:
		target.damage(randi_range(type.damage_range.x, type.damage_range.y))
	stats_manager.change_sanity(-randi_range(type.sanity_cost_range.x, type.sanity_cost_range.y))
	
	options_manager.enemy_turn()
	await enemy_manager.enemies_turn(stats_manager.sanity_bar.value as int, randf_range(type.difficulty_range.x, type.difficulty_range.y))
	options_manager._on_back_pressed()
