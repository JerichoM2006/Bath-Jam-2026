extends CanvasLayer
class_name Inventory

@export var item_list: VBoxContainer
@export var item_prefab: PackedScene

signal inventory_closed

func generate_inventory(items: Array[StringName]):
	for item in items:
		var instance: Item = item_prefab.instantiate()
		instance.set_label(item)
		item_list.add_child(instance)

func _on_close_pressed() -> void:
	inventory_closed.emit()
	queue_free()
