extends Node2D

@export var enemy_resource: EnemyResource
@export var battle_scene: PackedScene
@export var next_scene: PackedScene

var _player: Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	_start_fight()

func _start_fight() -> void:
	get_tree().paused = true
	
	var instance: FightingManager = battle_scene.instantiate()
	instance.enemy_resources.append(enemy_resource)
	instance.stats_manager.setup(100.0, 100.0, _player.stats_overworld.hurt_material)
	
	get_tree().current_scene.add_child.call_deferred(instance)
	
	MusicManager.instant_play(_player.fighting_music)
	var battle_info: Array = await instance.battle_finished
	get_tree().paused = false
	
	if battle_info[0]:
		_player.stats_overworld.health_bar.value = battle_info[1]
		_player.stats_overworld.sanity_bar.value = battle_info[2]
		MusicManager.play_music(_player.overworld_music)
		queue_free()
	else:
		get_tree().reload_current_scene()
