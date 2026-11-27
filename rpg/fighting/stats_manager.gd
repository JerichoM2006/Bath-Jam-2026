class_name StatsManager
extends Control

signal health_depleted
signal sanity_depleted

signal player_died

@export var health_bar: ProgressBar
@export var sanity_bar: ProgressBar

@export_group("Animation")
@export var tween_duration := 0.5
@export var flash_duration := 0.7

@export_group("Colours")
@export var health_color := Color(0.75, 0.1, 0.1)
@export var sanity_color := Color(0.3, 0.5, 0.9)
@export var increase_color := Color(0.3, 1.0, 0.4)
@export var decrease_color := Color(1.0, 0.65, 0.1)

@export_group("Sanity")
## How much health damage each point of overflow sanity loss does.
@export var overflow_multiplier := 1.0

var _targets := {}   # bar -> target value
var _tweens := {}    # bar -> active Tween


func _ready() -> void:
	_setup_bar(health_bar, health_color)
	_setup_bar(sanity_bar, sanity_color)


func _setup_bar(bar: ProgressBar, base_color: Color) -> void:
	# Give each bar its own fill stylebox so we can tint just the fill
	var existing := bar.get_theme_stylebox("fill")
	var style: StyleBoxFlat
	if existing is StyleBoxFlat:
		style = existing.duplicate()
	else:
		style = StyleBoxFlat.new()
	style.bg_color = base_color
	bar.add_theme_stylebox_override("fill", style)
	_targets[bar] = bar.value


func change_health(value: float) -> void:
	var new_value: float = clamp(_targets[health_bar] + value, health_bar.min_value, health_bar.max_value)
	_animate_bar(health_bar, new_value, health_color)
	if new_value <= health_bar.min_value:
		health_depleted.emit()
		if new_value <= 0:
			player_died.emit()


func change_sanity(value: float) -> void:
	var raw: float = _targets[sanity_bar] + value
	var new_value: float = clamp(raw, sanity_bar.min_value, sanity_bar.max_value)
	_animate_bar(sanity_bar, new_value, sanity_color)

	# Anything that would push sanity below its minimum spills over into health
	if raw < sanity_bar.min_value:
		var overflow := sanity_bar.min_value - raw
		sanity_depleted.emit()
		change_health(-overflow * overflow_multiplier)
	elif raw > sanity_bar.max_value:
		print(raw)
		var overflow := raw - sanity_bar.max_value
		change_health(overflow * overflow_multiplier)


func _animate_bar(bar: ProgressBar, new_value: float, base_color: Color) -> void:
	var old_value: float = _targets[bar]
	_targets[bar] = new_value
	if is_equal_approx(old_value, new_value):
		return

	# Stop any tween already running on this bar
	if _tweens.has(bar) and _tweens[bar] and _tweens[bar].is_valid():
		_tweens[bar].kill()

	# Flash colour depends on direction, then fades back to the base colour
	var style := bar.get_theme_stylebox("fill") as StyleBoxFlat
	style.bg_color = increase_color if new_value > old_value else decrease_color

	var tween := create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(bar, "value", new_value, tween_duration)
	tween.tween_property(style, "bg_color", base_color, flash_duration)
	_tweens[bar] = tween
