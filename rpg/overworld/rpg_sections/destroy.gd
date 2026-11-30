extends Sprite2D
class_name Destroyable


func _on_destroy() -> void:
	queue_free()
