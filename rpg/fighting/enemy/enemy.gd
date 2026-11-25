class_name Enemy
extends VBoxContainer

@export var health_bar: ProgressBar
@export var spirte: EnemySprite
@export var attacks: Array[AttackResource]

signal enemy_clicked(instance: Enemy)
signal enemy_died(instance: Enemy)

func _ready() -> void:
	spirte.clicked.connect(func(): enemy_clicked.emit(self))
	health_bar.value = health_bar.max_value

func damage(hp: int):
	health_bar.value -= hp
	if health_bar.value <= 0:
		enemy_died.emit(self)
		queue_free()
