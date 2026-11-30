class_name EnemyManager
extends Control

@export_group("References")
@export var qte_prefab: PackedScene
@export var enemy_prefab: PackedScene
@export var qte_layer: Control
@export var enemy_container: Control
@export var default_sprite: Texture2D

@export_group("QTE Scaling")
@export var min_sanity_duration_mult := 0.85
@export var max_sanity_damage_mult := 1.05
@export var difficulty_damage_influence := 0.1
@export var min_qte_duration := 0.25
@export var min_sanity_delay_mult := 0.8
@export var min_qte_delay := 0.15

var enemies: Array[Enemy]

signal enemies_defeated
signal hp_damage(value: int)
signal sanity_damage(value: int)

func enemies_turn(sanity: int, difficulty: float, attack: AttackResource) -> void:
	for enemy in enemies:
		enemy.jump_animation()
		await _create_qte(attack, sanity, difficulty)

func add_enemy(enemy: EnemyResource) -> void:
	var instance: Enemy = enemy_prefab.instantiate()
	instance.enemy_died.connect(remove_enemy)
	instance.spirte.texture = enemy.sprite
	instance.health_bar.max_value = enemy.max_health
	instance.attacks = enemy.attacks
	instance.name = enemy.name
	
	enemy_container.add_child(instance)
	enemies.append(instance)

func remove_enemy(enemy: Enemy) -> void:
	enemies.remove_at(enemies.find(enemy))
	if enemies.size() <= 0:
		enemies_defeated.emit()

func _create_qte(attack: AttackResource, sanity: int, difficulty: float) -> void:
	var duration_mult := _get_duration_mult(sanity, difficulty)
	var damage_mult := _get_damage_mult(sanity, difficulty)

	for _i in range(randi_range(attack.attack_amount.x, attack.attack_amount.y)):
		var damage := roundi(randi_range(attack.attack_damage.x, attack.attack_damage.y) * damage_mult)
		var san_damage := roundi(randi_range(attack.attack_sanity.x, attack.attack_sanity.y) * damage_mult)
		var duration := maxf(randf_range(attack.qte_duration.x, attack.qte_duration.y) * duration_mult, min_qte_duration)

		var instance: QTE = qte_prefab.instantiate()
		instance.finished.connect(func(success: bool):
			if not success:
				hp_damage.emit(-damage)
				sanity_damage.emit(-san_damage)
		)

		qte_layer.add_child(instance)
		instance.start(duration, _random_screen_position(instance))

		await get_tree().create_timer(randf_range(attack.qte_delay.x, attack.qte_delay.y) * _get_delay_mult(sanity, difficulty)).timeout

func _get_duration_mult(sanity: int, difficulty: float) -> float:
	var sanity_ratio := clampf(sanity / 100.0, 0.0, 1.0)
	var sanity_mult := lerpf(min_sanity_duration_mult, 1.0, sanity_ratio)
	return sanity_mult / maxf(difficulty, 0.01)

func _get_damage_mult(sanity: int, difficulty: float) -> float:
	var sanity_ratio := clampf(sanity / 100.0, 0.0, 1.0)
	var sanity_mult := lerpf(max_sanity_damage_mult, 1.0, sanity_ratio)
	var difficulty_mult := 1.0 + (difficulty - 1.0) * difficulty_damage_influence
	return sanity_mult * difficulty_mult

func _get_delay_mult(sanity: int, difficulty: float) -> float:
	var sanity_ratio := clampf(sanity / 100.0, 0.0, 1.0)
	var sanity_mult := lerpf(min_sanity_delay_mult, 1.0, sanity_ratio)
	return sanity_mult / sqrt(maxf(difficulty, 0.01))

func _random_screen_position(ctrl: Control) -> Vector2:
	var screen_size := get_viewport_rect().size
	var margin : Vector2 = Vector2(300, 500)
	var min_pos := margin
	var max_pos := screen_size - ctrl.size - margin
	return Vector2(randf_range(min_pos.x, max_pos.x), randf_range(min_pos.y, max_pos.y))
