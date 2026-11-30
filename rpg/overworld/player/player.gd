class_name Player
extends CharacterBody2D

@export_group("References")
@export var inventory_prefab: PackedScene
@export var player_sprite: AnimatedSprite2D
@export var static_material: ColorRect
@export var stats_overworld: StatsOverworld
@export var audio: AudioStreamPlayer

@export_group("Sounds")
@export var overworld_music: AudioStream
@export var fighting_music: AudioStream
@export var encounter_sound: AudioStream

@export_group("Parameters")
@export var speed: float = 500.0

@export_group("Testing")
@export var items: Array[StringName]

var _current_direction: Vector2 = Vector2.DOWN

func _ready() -> void:
	MusicManager.play_music(overworld_music)
	static_material.visible = false
	audio.volume_db = -60.0

func _process(_delta: float) -> void:
	_process_inventory()

func _physics_process(_delta: float) -> void:
	_movement()
	_animated_movement()

func _process_inventory() -> void:
	if Input.is_action_pressed("open_inventory"):
		get_tree().paused = true
		var instance: Inventory = inventory_prefab.instantiate()
		instance.generate_inventory(items)
		get_tree().current_scene.add_child(instance)
		await instance.inventory_closed
		get_tree().paused = false

func _movement() -> void:
	var direction_x := Input.get_axis("move_left", "move_right")
	var direction_y := -Input.get_axis("move_down", "move_up")
	var direction := Vector2(direction_x, direction_y).normalized()
	if direction:
		velocity = direction * speed
		audio.volume_db = 0.0
	else:
		audio.volume_db = -60.0
		velocity = velocity.move_toward(Vector2.ZERO, speed)
	
	move_and_slide()

func _animated_movement() -> void:
	if velocity.x > 0:
		player_sprite.play("right_walk")
		_current_direction = Vector2.RIGHT
	elif velocity.x < 0:
		player_sprite.play("left_walk")
		_current_direction = Vector2.LEFT
	elif velocity.y > 0:
		player_sprite.play("front_walk")
		_current_direction = Vector2.DOWN
	elif velocity.y < 0:
		player_sprite.play("back_walk")
		_current_direction = Vector2.UP
	else:
		if _current_direction == Vector2.RIGHT:
			player_sprite.play("right_idle")
		elif _current_direction == Vector2.LEFT:
			player_sprite.play("left_idle")
		elif _current_direction == Vector2.DOWN:
			player_sprite.play("front_idle")
		else:
			player_sprite.play("back_idle")
