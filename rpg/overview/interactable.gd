class_name Interactable
extends Node2D

@export var is_oneshot: bool = false
@export var dialogue_script: Array[DialogueResource] = []

@export_group("References")
@export var dialogue_prefab: PackedScene
@export var canvas: CanvasLayer

var _is_inside = false
var _can_continue = true

func _ready() -> void:
	canvas.reparent.call_deferred(get_tree().current_scene)
	canvas.visible = false

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("rpg_interact") and _can_continue:
		canvas.visible = false
		var instance: RPGDialogue = dialogue_prefab.instantiate()
		instance.rpg_script = dialogue_script
		get_tree().current_scene.add_child(instance)
		await instance.dialogue_finished
		_on_area_2d_body_entered(null)

func _on_area_2d_body_entered(_body: Node2D) -> void:
	if not _can_continue:
		return
	
	canvas.visible = true
	_is_inside = true
	_can_continue = true

func _on_area_2d_body_exited(_body: Node2D) -> void:
	canvas.visible = false
	_is_inside = false
	if not is_oneshot:
		_can_continue = true
