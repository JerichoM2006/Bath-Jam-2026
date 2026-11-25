class_name FightingManager
extends Control

@export_group("References")
@export var enemy_manager: EnemyManager
@export var options_manager: OptionsManager

@export_group("Attack Parameters")
@export var soft_damage: Vector2i = Vector2i(1, 5)
@export var normal_damage: Vector2i = Vector2i(5, 10)
@export var reckless_damage: Vector2i = Vector2i(10, 25)

@export_group("Testing")
@export var enemy_resources: Array[EnemyResource]

func _ready() -> void:
	for enemy in enemy_resources:
		enemy_manager.add_enemy(enemy)
	
	for enemy in enemy_manager.enemies:
		enemy.enemy_clicked.connect(options_manager.enemy_clicked)

func _on_options_panel_on_player_attack(type: OptionsManager.ATTACK_TYPES, target: Enemy) -> void:
	match type:
		OptionsManager.ATTACK_TYPES.SOFT:
			target.damage(randi_range(soft_damage.x, soft_damage.y))
		OptionsManager.ATTACK_TYPES.NORMAL:
			target.damage(randi_range(normal_damage.x, normal_damage.y))
		OptionsManager.ATTACK_TYPES.RECKLESS:
			target.damage(randi_range(reckless_damage.x, reckless_damage.y))
		_:
			push_warning("WARNING::fighting_manager.gd::_on_options_panel_on_player_attack::Unrecognised attack type")
	
	options_manager.enemy_turn()
	await enemy_manager.enemies_turn()
	options_manager._on_back_pressed()
