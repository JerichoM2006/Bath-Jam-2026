extends Button
class_name inventory_slot

var item : String
@onready var item_name : Label = get_node("item_name")
var inventory : Inventory

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func set_item(new_item : String):
	item = new_item
	update_label()

func remove_item():
	set_item("")
	
func update_label():
	item_name.text = item
