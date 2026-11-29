class_name FightingManager
extends CanvasLayer

@export_group("References")
@export var enemy_manager: EnemyManager
@export var options_manager: OptionsManager
@export var stats_manager: StatsManager

@export_group("Parameters")
@export var turn_switch_delay: float = 0.5

@export_group("Testing")
@export var enemy_resources: Array[EnemyResource]

signal battle_finished(won: bool, health: float, sanity: float)

func _ready() -> void:
	for enemy in enemy_resources:
		enemy_manager.add_enemy(enemy)
	
	for enemy in enemy_manager.enemies:
		enemy.enemy_clicked.connect(options_manager.enemy_clicked)

func _on_options_panel_on_player_attack(type: OptionAttack, target: Enemy) -> void:
	if target != null:
		target.damage(randi_range(type.damage_range.x, type.damage_range.y))
	stats_manager.change_sanity(-randi_range(type.sanity_cost_range.x, type.sanity_cost_range.y))
	
	var text: String = "You used %s" % [type.attack_name]
	text += ("" if target == null else " against %s" % target.name)
	text += "..."
	options_manager.typing_label.type_text(text)
	
	await options_manager.typing_label.typing_finished
	await get_tree().create_timer(turn_switch_delay).timeout
	
	options_manager.enemy_turn()
	await enemy_manager.enemies_turn(stats_manager.sanity_bar.value as int, randf_range(type.difficulty_range.x, type.difficulty_range.y))
	options_manager._on_back_pressed()


func _on_portrait_panel_player_died() -> void:
	battle_finished.emit(false, stats_manager.health_bar.value, stats_manager.sanity_bar.value)
	queue_free()

func _on_enemy_layer_enemies_defeated() -> void:
	await stats_manager.show_win()
	battle_finished.emit(true, stats_manager.health_bar.value, stats_manager.sanity_bar.value)
	queue_free()
