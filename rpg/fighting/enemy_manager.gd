class_name EnemyManager
extends Control

@export_group("References")
@export var qte_prefab: PackedScene
@export var enemy_prefab: PackedScene
@export var enemy_container: HBoxContainer 

var enemies: Array[Enemy]

signal combat_ended
signal hp_damage(value: int)
signal sanity_damage(value: int)

func enemies_turn() -> void:
	for enemy in enemies:
		await _create_qte(enemy.attacks.pick_random())

func add_enemy(enemy: EnemyResource) -> void:
	var instance: Enemy = enemy_prefab.instantiate()
	instance.enemy_died.connect(remove_enemy)
	instance.spirte.texture = enemy.sprite
	instance.health_bar.max_value = enemy.max_health
	instance.attacks = enemy.attacks
	
	enemy_container.add_child(instance)
	enemies.append(instance)

func remove_enemy(enemy: Enemy) -> void:
	enemies.remove_at(enemies.find(enemy))
	if enemies.size() <= 0:
		combat_ended.emit()

func _create_qte(attack: AttackResource) -> void:
	for _i in range(randi_range(attack.attack_amount.x, attack.attack_amount.y)):
		var lambda = func(success: bool):
			if not success:
				hp_damage.emit(-randi_range(attack.attack_damage.x, attack.attack_damage.y))
		
		var instance: QTE = qte_prefab.instantiate()
		instance.finished.connect(lambda)
		
		get_tree().current_scene.add_child(instance)
		instance.start(randf_range(attack.qte_duration.x, attack.qte_duration.y), _random_screen_position(instance))
		
		await get_tree().create_timer(randf_range(attack.qte_delay.x, attack.qte_delay.y)).timeout

func _random_screen_position(ctrl: Control) -> Vector2:
	var screen_size := get_viewport_rect().size
	var margin : Vector2 = Vector2(300, 500)
	var min_pos := margin
	var max_pos := screen_size - ctrl.size - margin
	return Vector2(randf_range(min_pos.x, max_pos.x), randf_range(min_pos.y, max_pos.y))
