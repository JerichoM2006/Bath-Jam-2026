class_name Enemy
extends VBoxContainer

@export var health_bar: ProgressBar
@export var spirte: EnemySprite

var manager: EnemyManager

signal enemy_clicked(Enemy)

func _ready() -> void:
	spirte.clicked.connect(func(): enemy_clicked.emit(self))

func _exit_tree() -> void:
	manager.remove_enemy(self)
