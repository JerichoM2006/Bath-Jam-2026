extends Node

@export_group("References")
@export var primary_player: AudioStreamPlayer2D
@export var secondary_player: AudioStreamPlayer2D

@export_group("Parameters")
@export var fading_time: float = 1.0

var current_player: AudioStreamPlayer2D
var tween: Tween

func _ready() -> void:
	current_player = primary_player

func play_music(stream: AudioStream) -> void:
	if current_player.stream == stream:
		return
	var next_player: AudioStreamPlayer2D = secondary_player if current_player == primary_player else primary_player
	
	if tween and tween.is_running():
		tween.kill()
	
	next_player.stream = stream
	next_player.volume_db = -80.0
	next_player.play()
	
	tween = create_tween().set_parallel(true)
	
	tween.tween_property(
		current_player,
		"volume_db",
		-80.0,
		fading_time
	)
	
	tween.tween_property(
		next_player,
		"volume_db",
		0.0,
		fading_time
	)
	
	current_player = next_player

func instant_play(stream: AudioStream) -> void:
	if current_player.stream == stream and current_player.playing:
		return

	if tween and tween.is_running():
		tween.kill()

	var next_player: AudioStreamPlayer2D = secondary_player if current_player == primary_player else primary_player
	next_player.stream = stream
	next_player.volume_db = 0.0
	next_player.play()

	current_player.stop()
	current_player = next_player

func stop_music() -> void:
	if tween and tween.is_running():
		tween.kill()
	
	tween = create_tween().set_parallel(true)
	
	for player in [primary_player, secondary_player]:
		if player.playing:
			tween.tween_property(
				player,
				"volume_db",
				-80.0,
				fading_time
			)
	
	tween.chain().tween_callback(func():
		primary_player.stop()
		secondary_player.stop()
	)
