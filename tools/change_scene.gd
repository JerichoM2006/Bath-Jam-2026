class_name ChangeScene
extends Node

@export var new_scene: PackedScene

func change_scene() -> void:
	get_tree().change_scene_to_packed(new_scene)
