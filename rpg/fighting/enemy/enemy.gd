class_name Enemy
extends VBoxContainer

@export var health_bar: ProgressBar
@export var spirte: EnemySprite
@export var attacks: Array[AttackResource]

@export_group("Animation")
@export var tween_duration := 0.4
@export var flash_duration := 0.6
@export var death_fade_duration := 0.4
@export var jump_height := 24.0
@export var jump_duration := 0.3

@export_group("Colours")
@export var health_color := Color(0.75, 0.1, 0.1)
@export var damage_color := Color(1.0, 0.65, 0.1)
@export var heal_color := Color(0.3, 1.0, 0.4)
@export var hit_flash_color := Color(1.0, 0.4, 0.4)

signal enemy_clicked(instance: Enemy)
signal enemy_died(instance: Enemy)

var _target_health: float
var _bar_tween: Tween
var _sprite_tween: Tween
var _fill_style: StyleBoxFlat
var _dead := false


func _ready() -> void:
	spirte.clicked.connect(func(): enemy_clicked.emit(self))
	health_bar.value = health_bar.max_value
	_target_health = health_bar.value
	_setup_fill_style()


func _setup_fill_style() -> void:
	# Own copy of the fill stylebox so tinting one enemy doesn't tint them all
	var existing := health_bar.get_theme_stylebox("fill")
	if existing is StyleBoxFlat:
		_fill_style = existing.duplicate()
	else:
		_fill_style = StyleBoxFlat.new()
	_fill_style.bg_color = health_color
	health_bar.add_theme_stylebox_override("fill", _fill_style)


func damage(hp: float) -> void:
	_change_health(-hp)


func heal(hp: float) -> void:
	_change_health(hp)


var _jump_tween: Tween


func jump_animation() -> void:
	if _dead:
		return
	# Ignore if already mid-jump so the sprite can't drift from its rest position
	if _jump_tween and _jump_tween.is_valid():
		return

	var rest_y := spirte.position.y
	var half := jump_duration * 0.5

	_jump_tween = create_tween()
	_jump_tween.tween_property(spirte, "position:y", rest_y - jump_height, half) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_jump_tween.tween_property(spirte, "position:y", rest_y, half) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	await _jump_tween.finished


func _change_health(delta: float) -> void:
	if _dead:
		return

	var old_value := _target_health
	_target_health = clamp(_target_health + delta, health_bar.min_value, health_bar.max_value)
	if is_equal_approx(old_value, _target_health):
		return

	_animate_bar(_target_health > old_value)

	if delta < 0.0:
		_flash_sprite()

	# Logical death happens immediately, so game logic isn't kept waiting on animations
	if _target_health <= health_bar.min_value:
		_die()


func _animate_bar(increased: bool) -> void:
	if _bar_tween and _bar_tween.is_valid():
		_bar_tween.kill()

	_fill_style.bg_color = heal_color if increased else damage_color

	_bar_tween = create_tween().set_parallel(true)
	_bar_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_bar_tween.tween_property(health_bar, "value", _target_health, tween_duration)
	_bar_tween.tween_property(_fill_style, "bg_color", health_color, flash_duration)


func _flash_sprite() -> void:
	if _sprite_tween and _sprite_tween.is_valid():
		_sprite_tween.kill()

	spirte.modulate = hit_flash_color
	_sprite_tween = create_tween()
	_sprite_tween.tween_property(spirte, "modulate", Color.WHITE, 0.25)


func _die() -> void:
	_dead = true
	enemy_died.emit(self)
	
	# Let the bar finish draining, then fade out and remove
	if _bar_tween and _bar_tween.is_valid():
		await _bar_tween.finished
	
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 0.0, death_fade_duration)
	await fade.finished
	
	queue_free()
