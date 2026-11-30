class_name StatsOverworld
extends CanvasLayer

@export_group("References")
@export var health_bar: ProgressBar
@export var sanity_bar: ProgressBar
@export var portrait: TextureRect
@export var hurt_material: ColorRect

@export_group("Sprite Parameters")
@export var health_threshold: float = 0.5
@export var sanity_threshold: float = 0.5

@export_group("Sprites")
@export var normal_sprite: Texture2D
@export var low_health_sprite: Texture2D
@export var low_sanity_sprite: Texture2D
@export var both_sprite: Texture2D
#@export var happy_sprite: Texture2D

func _ready() -> void:
	portrait.texture = normal_sprite

func _process(_delta: float) -> void:
	var value: float = ((health_bar.max_value - health_bar.value) / health_bar.max_value) * 0.5
	hurt_material.material.set_shader_parameter("intensity", value)
	
	if health_bar.value < health_bar.max_value * health_threshold and sanity_bar.value < sanity_bar.max_value * sanity_threshold:
		portrait.texture = both_sprite
	elif health_bar.value < health_bar.max_value * health_threshold:
		portrait.texture = low_health_sprite
	elif sanity_bar.value < sanity_bar.max_value * sanity_threshold:
		portrait.texture = low_sanity_sprite
	else:
		portrait.texture = normal_sprite

func _health_changed(value: float) -> void:
	if value < health_bar.max_value * health_threshold:
		portrait.texture = low_health_sprite
	elif sanity_bar.value > sanity_bar.max_value * sanity_threshold and health_bar.value > health_bar.max_value * health_threshold:
		portrait.texture = normal_sprite

func _sanity_changed(value: float) -> void:
	if value < sanity_bar.max_value * sanity_threshold and health_bar.value > health_bar.max_value * health_threshold:
		portrait.texture = low_sanity_sprite
	elif sanity_bar.value > sanity_bar.max_value * sanity_threshold and health_bar.value > health_bar.max_value * health_threshold:
		portrait.texture = normal_sprite
