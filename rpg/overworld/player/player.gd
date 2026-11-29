class_name Player
extends CharacterBody2D

@export_group("References")
@export var inventory_prefab: PackedScene
@export var player_sprite: AnimatedSprite2D
@export var stats_overworld: StatsOverworld

@export_group("Parameters")
@export var speed: float = 300.0

@export_group("Testing")
@export var items: Array[StringName]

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
	else:
		velocity = velocity.move_toward(Vector2.ZERO, speed)
	
	move_and_slide()

func _animated_movement() -> void:
	if abs(velocity.x) != 0:
		player_sprite.play("side_walk")
		player_sprite.flip_h = velocity.x < 0
	elif velocity.y > 0:
		player_sprite.play("front_walk")
	elif velocity.y < 0:
		player_sprite.play("back_walk")
	else:
		player_sprite.play("default")
