class_name Door
extends Node2D

@export var is_locked: bool = false
@export var interactable: Interactable
@export var animated_sprite: AnimatedSprite2D
@export var static_body: StaticBody2D
@export var audio: AudioStreamPlayer

func _ready() -> void:
	if is_locked:
		animated_sprite.play("close")
	else:
		static_body.queue_free()
		animated_sprite.play("open")
	
	if interactable:
		interactable.accepted_script_finished.connect(open)

func open() -> void:
	animated_sprite.play("opening")
	animated_sprite.play("open")
	audio.play()
	await audio.finished
	static_body.queue_free()
