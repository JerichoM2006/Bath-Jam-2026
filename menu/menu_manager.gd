class_name MenuManager
extends CanvasLayer

@export_group("Controls")
@export var main_options: Control
@export var chapter_options: Control
@export var credits: Control

@export_group("Scenes")
@export_file("*.tscn") var chapter1: String
@export_file("*.tscn") var chapter2: String
@export_file("*.tscn") var chapter3: String

@export_group("Music")
@export var menu_intro: AudioStream
@export var menu_music: AudioStream

func _ready() -> void:
	MusicManager.instant_play(menu_intro)
	await MusicManager.current_player.finished
	MusicManager.instant_play(menu_music)
	_on_back_pressed()

func _on_start_button_pressed() -> void:
	TransitionManager.change_scene(chapter1)

func _on_chapter_button_pressed() -> void:
	main_options.visible = false
	chapter_options.visible = true
	credits.visible = false

func _on_credits_pressed() -> void:
	main_options.visible = false
	chapter_options.visible = false
	credits.visible = true

func _on_back_pressed() -> void:
	main_options.visible = true
	chapter_options.visible = false
	credits.visible = false

func _on_chapter_2_pressed() -> void:
	TransitionManager.change_scene(chapter2)

func _on_chapter_3_pressed() -> void:
	TransitionManager.change_scene(chapter3)
