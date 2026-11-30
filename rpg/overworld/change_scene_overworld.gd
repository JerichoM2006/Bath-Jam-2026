class_name ChangeSceneOverworld
extends Node

@export_file("*.tscn") var next_scene: String

func _on_next_scene() -> void:
	TransitionManager.change_scene(next_scene)
