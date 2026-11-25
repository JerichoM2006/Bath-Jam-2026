class_name EnemyManager
extends Control

@export_group("References")
@export var enemy_prefab: PackedScene
@export var enemy_container: HBoxContainer 

var enemies: Array[Enemy]

signal combat_ended

func add_enemy(enemy: EnemyResource) -> void:
	var instance: Enemy = enemy_prefab.instantiate()
	instance.spirte.texture = enemy.sprite
	instance.manager = self
	
	enemy_container.add_child(instance)
	enemies.append(instance)

func remove_enemy(enemy: Enemy) -> void:
	enemies.remove_at(enemies.find(enemy))
	if enemies.size() <= 0:
		combat_ended.emit()
