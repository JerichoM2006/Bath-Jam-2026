extends Control
class_name Inventory

var slots : Array[inventory_slot]
@onready var window : Panel = get_node("inventory_window")
@onready var info_text : Label = get_node("inventory_window/info_text")
@export var starting_items : Array[String]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	toggle_window(false)
	
	for child in get_node("InventoryWindow/SlotContainer").get_children():
		slots.append(child)
		child.set_item(null)
		child.inventory = self


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("inventory"):
		toggle_window(!window.visible)

func toggle_window (open : bool):
	window.visible = open

	
func add_item (item : String):
	var slot = get_slot_to_add(item)
	
	if slot == null:
		return

	if slot.item == "":
		slot.set_item(item)

	
func remove_item (item : String):
	var slot = get_slot_to_remove(item)
  
	if slot == null or slot.item == item:
		return
  
	slot.remove_item()
	
func get_slot_to_add (item : String) -> inventory_slot:
	for slot in slots:
		if slot.item == "":
			return slot
	
	return null
		
func get_slot_to_remove (item : String) -> inventory_slot:
	for slot in slots:
		if slot.item == item:
			return slot
			
	return null
