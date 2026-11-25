extends CharacterBody2D

const SPEED : int = 300
@onready var timer : Timer = $movement_timer

func _ready() -> void:
	timer.timeout.connect(_get_direction)
	timer.start()

	

func _physics_process(delta: float) -> void:
	move_and_slide()



func _get_direction() -> void:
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
	
	velocity = direction * SPEED

	

	
