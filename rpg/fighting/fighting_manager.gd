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

var _enemy_attk: AttackResource

func _ready() -> void:
	for enemy in enemy_resources:
		enemy_manager.add_enemy(enemy)
	
	if enemy_manager.enemies.size():
		enemy_manager.default_sprite = enemy_resources[0].sprite
		options_manager.enemy = enemy_manager.enemies[0]
		_enemy_attk = enemy_manager.enemies[0].attacks.pick_random()
	
	await get_tree().create_timer(1.0).timeout
	if enemy_manager.enemies.size():
		enemy_manager.enemies[0].spirte.texture = _enemy_attk.sprite

func _on_options_panel_on_player_attack(type: OptionAttack, target: Enemy) -> void:
	if target != null:
		target.damage(randi_range(type.damage_range.x, type.damage_range.y))
	stats_manager.change_sanity(-randi_range(type.sanity_cost_range.x, type.sanity_cost_range.y))
	
	if enemy_manager.enemies.size():
		var text: String = "You used %s" % [type.attack_name]
		text += ("" if target == null else " against %s" % target.name)
		text += "..."
		options_manager.typing_label.type_text(text)
	
	await options_manager.typing_label.typing_finished
	await get_tree().create_timer(turn_switch_delay).timeout
	
	if enemy_manager.enemies.size():
		options_manager.enemy_turn()
	await enemy_manager.enemies_turn(stats_manager.sanity_bar.value as int, randf_range(type.difficulty_range.x, type.difficulty_range.y), _enemy_attk)
	
	if enemy_manager.enemies.size():
		_enemy_attk = enemy_manager.enemies[0].attacks.pick_random()
		await get_tree().create_timer(1.0).timeout
		if enemy_manager.enemies.size():
			enemy_manager.enemies[0].spirte.texture = _enemy_attk.sprite
		
		options_manager._on_back_pressed()
	else:
		await stats_manager.show_win()
	


func _on_portrait_panel_player_died() -> void:
	battle_finished.emit(false, stats_manager.health_bar.value, stats_manager.sanity_bar.value)
	queue_free()

func _on_enemy_layer_enemies_defeated() -> void:
	options_manager.typing_label.type_text("You survived...")
	await stats_manager.show_win()
	battle_finished.emit(true, stats_manager.health_bar.value, stats_manager.sanity_bar.value)
	queue_free()
