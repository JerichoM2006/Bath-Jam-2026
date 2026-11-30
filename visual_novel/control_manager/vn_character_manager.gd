class_name VNCharacterManager
extends Control

@export var character_height: float = 900
@export var character_left: TextureRect
@export var character_middle: TextureRect
@export var character_right: TextureRect

enum Slot {LEFT, MIDDLE, RIGHT}

func _ready() -> void:
	character_left.texture = null
	character_middle.texture = null
	character_right.texture = null

func get_slot_node(slot: Slot) -> TextureRect:
	match slot:
		Slot.LEFT: return character_left
		Slot.RIGHT: return character_right
		_: return character_middle

func show_character(slot: Slot, tex: Texture2D) -> void:
	if not tex:
		exit(slot)
		return
	
	var parsed_slot: TextureRect = get_slot_node(slot)
	parsed_slot.texture = tex
	parsed_slot.size = tex.get_size()
	
	var s := character_height / parsed_slot.texture.get_height()
	parsed_slot.scale = Vector2(s, s)
	parsed_slot.position = Vector2(-parsed_slot.size.x / 2.0, -parsed_slot.size.y)
	parsed_slot.pivot_offset = Vector2(parsed_slot.size.x / 2.0, parsed_slot.size.y)

func enter(slot: Slot) -> void:
	var sprite: TextureRect = get_slot_node(slot)
	
	sprite.modulate.a = 0.0
	var start_x := sprite.position.x - 60
	var end_x := sprite.position.x
	sprite.position.x = start_x
	var t := create_tween().set_parallel(true)
	t.tween_property(sprite, "modulate:a", 1.0, 0.3)
	t.tween_property(sprite, "position:x", end_x, 0.3).set_trans(Tween.TRANS_SINE)

func exit(slot: Slot) -> void:
	var sprite: TextureRect = get_slot_node(slot)
	var t := create_tween()
	t.tween_property(sprite, "modulate:a", 0.0, 0.25)
	sprite.modulate.a = 1.0
	sprite.texture = null
