class_name QTE
extends Control

signal finished(success: bool)

@export var target_scale := 0.4          # ring scale when it lines up with the gold
@export var tolerance := 0.08             # how far from target_scale still counts
@export var feedback_time := 0.4         # total time the feedback plays
@export var hit_color := Color("4cff6a")
@export var miss_color := Color("ff4c4c")

@onready var target: TextureRect = $Target
@onready var ring: TextureRect = $Ring

var _duration := 1.0
var _start_scale := 1.0
var _elapsed := 0.0
var _running := false
var _tween: Tween
var _target_base_pos: Vector2

func _ready():
	visible = false
	pivot_offset = size / 2.0   # the QTE scales from its centre
	for node in [target, ring]:
		node.pivot_offset = node.size / 2.0
	_target_base_pos = target.position

func start(new_duration: float, new_position: Vector2, new_scale: Vector2 = Vector2.ONE, new_start_scale := 1.0):
	if _tween:
		_tween.kill()
	# apply the inputs
	_duration = new_duration
	_start_scale = new_start_scale
	position = new_position
	scale = new_scale
	# reset everything from any previous run
	_elapsed = 0.0
	modulate = Color.WHITE
	ring.scale = Vector2.ONE * _start_scale
	ring.modulate = Color.WHITE
	target.scale = Vector2.ONE
	target.modulate = Color.WHITE
	target.position = _target_base_pos
	_running = true
	visible = true

func _process(delta):
	if not _running:
		return
	_elapsed += delta
	var t := _elapsed / _duration
	# shrinks past the target so there's a window to miss
	var end_scale := target_scale - tolerance * 2.0
	ring.scale = Vector2.ONE * lerpf(_start_scale, end_scale, t)
	if t >= 1.0:
		_finish(false)

func _unhandled_input(event):
	if not _running:
		return
	if event is InputEventKey and event.keycode == KEY_SPACE and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		_finish(abs(ring.scale.x - target_scale) <= tolerance)

func _finish(success: bool):
	_running = false  # stops the ring, so it freezes where you pressed
	var color := hit_color if success else miss_color
	ring.modulate = color
	target.modulate = color

	_tween = create_tween()
	if success:
		_play_hit(_tween)
	else:
		_play_miss(_tween)
	# fade the whole QTE out
	_tween.tween_property(self, "modulate:a", 0.0, feedback_time * 0.4)
	await _tween.finished

	visible = false
	modulate = Color.WHITE
	finished.emit(success)

func _play_hit(tw: Tween):
	tw.tween_property(target, "scale", Vector2.ONE * 1.25, feedback_time * 0.2) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(target, "scale", Vector2.ONE, feedback_time * 0.2)

func _play_miss(tw: Tween):
	var step := feedback_time * 0.1
	for offset in [12.0, -12.0, 8.0, -8.0]:
		tw.tween_property(target, "position:x", _target_base_pos.x + offset, step)
	tw.tween_property(target, "position:x", _target_base_pos.x, step)
