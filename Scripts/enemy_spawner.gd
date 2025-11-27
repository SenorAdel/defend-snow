extends Node2D
class_name EnemySpawner

@export var enemy_scene: PackedScene        # Enemy1.tscn
@export var portal_scene: PackedScene       # portal.tscn
@export var spawn_points: NodePath          # node with Marker2D children
@export var base_node: NodePath             # Base in the level

@export var time_before_spawn_min := 3.0
@export var time_before_spawn_max := 5.0
@export var time_between_enemies := 0.3

var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()

func spawn_wave(mob_count: int, hp_multiplier: float, wave_manager: Node) -> void:
	# --- safety + debug for base and spawn points ---
	if base_node == NodePath():
		push_error("EnemySpawner: base_node is not set in Inspector.")
		return
	if spawn_points == NodePath():
		push_error("EnemySpawner: spawn_points is not set in Inspector.")
		return

	var base := get_node_or_null(base_node) as Node2D
	if base == null:
		push_error("EnemySpawner: could not find Base at path '%s'." % base_node)
		return

	var sp := get_node_or_null(spawn_points)
	if sp == null:
		push_error("EnemySpawner: could not find SpawnPoints at path '%s'." % spawn_points)
		return

	# --- pick random marker ---
	var marker_index := rng.randi_range(0, sp.get_child_count() - 1)
	var marker := sp.get_child(marker_index) as Marker2D
	print("Spawning wave at marker", marker_index, "pos", marker.global_position)

	# spawn portal
	var portal := portal_scene.instantiate() as Node2D
	portal.global_position = marker.global_position
	get_tree().current_scene.add_child(portal)

	# wait before spawning enemies
	var delay := rng.randf_range(time_before_spawn_min, time_before_spawn_max)
	await get_tree().create_timer(delay).timeout

	# spawn enemies one-by-one
	for i in range(mob_count):
		var enemy := enemy_scene.instantiate() as Node2D
		enemy.position = portal.position
		if ((enemy.position - base.position).x > 0):
			enemy.get_child(0).flip_h = true
		get_tree().current_scene.add_child(enemy)

		if enemy.has_method("set_base"):
			enemy.call("set_base", base)

		if enemy.has_method("apply_wave_scaling"):
			enemy.call("apply_wave_scaling", hp_multiplier)

		wave_manager.call("on_enemy_spawned")
		if enemy.has_signal("died"):
			enemy.connect("died", Callable(wave_manager, "on_enemy_died"))

		await get_tree().create_timer(time_between_enemies).timeout

	# NEW:
	portal.queue_free()  # after all enemies are spawned, delete the portal
