# transition_manager.gd
extends Node

@export var panel: Panel
@export var transition_time: float = 0.4  # seconds per fade

var _busy := false

func change_scene(scene: String) -> void:
	if _busy or scene == null or panel == null:
		return
	_busy = true
	panel.mouse_filter = Control.MOUSE_FILTER_STOP  # block clicks during transition

	# Panel's current opacity -> fully opaque
	await create_tween().tween_property(panel, "modulate:a", 1.0, transition_time).finished

	# Swap scene
	get_tree().change_scene_to_file(scene)
	await get_tree().process_frame

	# Fully opaque -> 0
	await create_tween().tween_property(panel, "modulate:a", 0.0, transition_time).finished

	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false
