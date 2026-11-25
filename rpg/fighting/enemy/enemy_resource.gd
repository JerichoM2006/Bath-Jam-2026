class_name EnemyResource
extends Resource

@export_group("General")
@export var name: String
@export var max_health: int
@export var sprite: Texture2D

@export_group("Attacks")
@export var attacks: Array[AttackResource]
