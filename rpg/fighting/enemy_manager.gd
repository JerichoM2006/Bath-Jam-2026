class_name EnemyManager
extends Control

@export var enemy_prefab: PackedScene
@export var enemy_container: HBoxContainer 

func add_enemy(enemy: EnemyResource) -> void:
	var instance: Enemy = enemy_prefab.instantiate()
	instance.spirte.texture = enemy.sprite
	enemy_container.add_child(instance)
