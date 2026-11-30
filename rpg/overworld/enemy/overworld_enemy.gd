class_name OverworldEnemy
extends CharacterBody2D

@export_group("Main References")
@export var enemy_resource: EnemyResource
@export var patrol_path: Path2D

@export_group("References Constant")
@export var agent: NavigationAgent2D
@export var nav_timer: Timer
@export var battle_scene: PackedScene

@export_group("Parameters")
@export var speed: float = 500
@export var abandon_distance: float = 1250.0
@export var wait_time: float = 1.0
@export var sight_distance: float = 600.0
@export_flags_2d_physics var sight_mask := 1  

var _player: Player

var _last_position: Vector2
var _points: Array[Vector2]
var _point_index: int = 0
var _is_waiting: bool = false
var _direction: int = 1

enum State {PATROL, CHASE}
var _current_state: State = State.PATROL

signal starting_fight()

func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player")
	
	var curve: Curve2D = patrol_path.curve
	for i in curve.point_count:
		_points.append(patrol_path.to_global(curve.get_point_position(i)))
	
	await get_tree().physics_frame     
	if _points.size() > 0:
		agent.target_position = _points[0]
	
	_last_position = _closest_patrol_point()

func _physics_process(_delta: float) -> void:
	match _current_state:
		State.PATROL:
			_patrol()
			if _can_see_player() and global_position.distance_to(_last_position) < abandon_distance:
				_current_state = State.CHASE
				_last_position = _closest_patrol_point()
		State.CHASE:
			_chase()
			if global_position.distance_to(_last_position) > abandon_distance:
				_current_state = State.PATROL
	
	move_and_slide()

func _chase() -> void:
	if agent.is_navigation_finished() or not _player:
		return
	
	var next_pos: Vector2 = agent.get_next_path_position()
	velocity = global_position.direction_to(next_pos) * speed

func _patrol() -> void:
	if _points.is_empty() or _is_waiting:
		return
	
	if agent.is_navigation_finished():
		_next_point()
		return
	
	var next_pos: Vector2 = agent.get_next_path_position()
	velocity = global_position.direction_to(next_pos) * speed

func _next_point() -> void:
	_is_waiting = true
	velocity = Vector2.ZERO
	await get_tree().create_timer(wait_time).timeout
	
	if _point_index + _direction >= _points.size() or _point_index + _direction < 0:
		_direction *= -1
	
	_point_index += _direction
	agent.target_position = _points[_point_index]
	_is_waiting = false

func _closest_patrol_point() -> Vector2:
	var distance: float = 1000000
	var smallest_point: Vector2 = Vector2.ZERO
	
	for point in _points:
		var new_dist: float = global_position.distance_to(point)
		if new_dist < distance:
			distance = new_dist
			smallest_point = point
	
	return smallest_point

func _can_see_player() -> bool:
	if _player == null:
		return false
	
	if global_position.distance_to(_player.global_position) > sight_distance:
		return false

	var query := PhysicsRayQueryParameters2D.create(
		global_position,
		_player.global_position,
		sight_mask,
		[get_rid()]          
	)
	var result := get_world_2d().direct_space_state.intersect_ray(query)
	
	return result.is_empty() or result.collider == _player

func _start_fight() -> void:
	starting_fight.emit()
	get_tree().paused = true
	MusicManager.play_music(_player.encounter_sound)
	
	_player.velocity = Vector2.ZERO
	
	var length: float = _player.encounter_sound.get_length()
	
	_player.static_material.visible = true
	_player.static_material.material.set_shader_parameter("intensity", 0.0)
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS) 
	tween.tween_property(_player.static_material.material, "shader_parameter/intensity", 1.0, length)
	print(_player.static_material.material.get_shader_parameter("intensity"))
	await get_tree().process_frame
	await MusicManager.current_player.finished
	if tween.is_running():
		await tween.finished
	print(_player.static_material.material.get_shader_parameter("intensity"))
	_player.static_material.material.set_shader_parameter("intensity", 0.0)
	_player.static_material.visible = false
	
	var instance: FightingManager = battle_scene.instantiate()
	instance.enemy_resources.append(enemy_resource)
	instance.stats_manager.setup(_player.stats_overworld.health_bar.value, _player.stats_overworld.sanity_bar.value, _player.stats_overworld.hurt_material)
	
	get_tree().current_scene.add_child(instance)
	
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

func _on_nav_timer_timeout() -> void:
	match _current_state:
		State.CHASE:
			agent.target_position = _player.global_position

func _on_fight_area_body_entered(body: Node2D) -> void:
	if body is Player:
		_start_fight()
