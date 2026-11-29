class_name Interactable
extends Node2D

@export_group("Flags")
@export var is_oneshot: bool = false
@export var is_automatic: bool = false

@export_group("Items")
@export var needed_items: Array[StringName] = []
@export var given_items: Array[StringName] = []

@export_group("Scripts")
@export var dialogue_script: Array[DialogueResource] = []
@export var rejected_script: Array[DialogueResource] = []

@export_group("References")
@export var canvas: CanvasLayer
@export var area: Area2D

signal accepted_script_finished()
signal rejected_script_finished()

var _player: Player

# Not my way of doing but to avoid needing to reassign it everytime
var _dialogue_prefab: PackedScene = preload("res://rpg/overworld/dialogue/rpg_dialogue.tscn")

var _is_inside = false
var _can_continue = true

func _ready() -> void:
	canvas.visible = false
	
	_player = get_tree().get_first_node_in_group("player")
	
	area.body_entered.connect(_on_area_2d_body_entered)
	area.body_exited.connect(_on_area_2d_body_exited)

func _process(_delta: float) -> void:
	if (Input.is_action_just_pressed("rpg_interact") or is_automatic) and _is_inside and _can_continue:
		_can_continue = false
		canvas.visible = false
		
		var has_dependency: bool = _has_dependency()
		var instance: RPGDialogue = _dialogue_prefab.instantiate()
		instance.rpg_script = dialogue_script if has_dependency else rejected_script
		get_tree().current_scene.add_child(instance)
		
		await instance.dialogue_finished
		if has_dependency:
			_player.items += given_items
			given_items = []
			
			accepted_script_finished.emit()
		else:
			rejected_script_finished.emit()
		
		_on_area_2d_body_entered(null)

func _on_area_2d_body_entered(_body: Node2D) -> void:
	if not _body:
		return
	if not _body.is_in_group("player"):
		return
	if not _can_continue and is_oneshot:
		return
	
	canvas.visible = true
	_is_inside = true
	_can_continue = true

func _on_area_2d_body_exited(_body: Node2D) -> void:
	if not _body:
		return
	if not _body.is_in_group("player"):
		return
	
	canvas.visible = false
	_is_inside = false
	_can_continue = false

func _has_dependency() -> bool:
	for need in needed_items:
		if not need in _player.items:
			return false
	return true
