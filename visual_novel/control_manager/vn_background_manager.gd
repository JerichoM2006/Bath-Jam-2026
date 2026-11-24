class_name VNBackgroundManager
extends Control

@export var background: TextureRect
@export var background_next: TextureRect

var _bg_tween: Tween

func change_background(tex: Texture2D, duration: float = 0.6) -> void:
	if _bg_tween and _bg_tween.is_valid():
		_bg_tween.kill()
		_finish_bg_swap()   

	if background.texture == null:
		background.texture = tex
		return

	background_next.texture = tex
	background_next.modulate.a = 0.0
	background_next.visible = true

	_bg_tween = create_tween()
	_bg_tween.tween_property(background_next, "modulate:a", 1.0, duration)
	_bg_tween.finished.connect(_finish_bg_swap)

func _finish_bg_swap() -> void:
	background.texture = background_next.texture
	background_next.visible = false
	background_next.modulate.a = 0.0
