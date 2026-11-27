extends CharacterBody2D

@export var speed : int = 300
@onready var detection : Area2D = $detection_area
@export var move_time : float = 1.0
var player : Node2D = null

var _desired_velocity: Vector2 = Vector2.ZERO

func _ready() -> void:
	detection.body_entered.connect(_on_body_entered)
	detection.body_exited.connect(_on_body_exited)
	
	_get_direction()

func _physics_process(_delta: float) -> void:
	if player:
		velocity = speed * global_position.direction_to(player.global_position)
	
	velocity = Vector2(_desired_velocity.x, 0) if _desired_velocity.x != 0 else Vector2(0, _desired_velocity.y)

func _get_direction() -> void:
	if player == null:
		var direction : Vector2 = Vector2.ZERO
		var random : int = randi() % 4
		if random == 0:
			direction = Vector2.LEFT
		elif random == 1:
			direction = Vector2.RIGHT
		elif random == 2:
			direction = Vector2.LEFT
		elif random == 3:
			direction = Vector2.RIGHT
		
		_desired_velocity = direction * speed
		await get_tree().create_timer(move_time).timeout
		_desired_velocity = Vector2.ZERO
	else:
		return

func _on_body_entered(body : Node2D) -> void:
	if body.is_in_group("player"):
		player = body

func _on_body_exited(body : Node2D) -> void:
	if body == player:
		player = null
		velocity = Vector2.ZERO
