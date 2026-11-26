extends CharacterBody2D

@export var speed : int = 300
@onready var timer : Timer = $movement_timer
@onready var detection : Area2D = $detection_area
@export var move_time : float = 1.0
var player : Node2D = null

func _ready() -> void:
	timer.timeout.connect(_get_direction)
	detection.body_entered.connect(_on_body_entered)
	detection.body_exited.connect(_on_body_exited)
	timer.start()

	

func _physics_process(delta: float) -> void:
	if player:
		velocity = speed * global_position.direction_to(player.global_position)
	
	var acc_velocity : Vector2 = velocity
	velocity = Vector2(acc_velocity.x,0)
	move_and_slide()
	velocity = Vector2(0,acc_velocity.y)
	move_and_slide()

func _get_direction() -> void:
	if player == null:
		var direction : Vector2 = Vector2.ZERO
		var random : int = randi() % 4
		if random == 0:
			direction = Vector2.LEFT
		elif random == 1:
			direction = Vector2.RIGHT
		elif random == 2:
			direction = Vector2.UP
		elif random == 3:
			direction = Vector2.DOWN
		
		velocity = direction * speed
		await get_tree().create_timer(move_time).timeout
		velocity = Vector2.ZERO
	
	else:
		return
	
func _on_body_entered(body : Node2D) -> void:
	if body.is_in_group("player"):
		player = body

func _on_body_exited(body : Node2D) -> void:
	if body == player:
		player = null
		velocity = Vector2.ZERO
		
		
	
	

	
