extends Node

@export var spawner: EnemySpawner
@export var start_mobs := 2
@export var growth := 1.5

signal wave_started
signal wave_finished

var wave_running := false
var wave_number := 0
var alive_enemies := 0

func start_wave() -> void:
	if wave_running:
		return

	wave_running = true
	alive_enemies = 0
	wave_number += 1
	wave_started.emit()

	var mobs := int(round(start_mobs * pow(growth, wave_number - 1)))
	var hp_mult := pow(growth, wave_number - 1)

	# IMPORTANT: pass self as 3rd argument
	spawner.spawn_wave(mobs, hp_mult, self)

func on_enemy_spawned() -> void:
	alive_enemies += 1

func on_enemy_died() -> void:
	alive_enemies -= 1                    # one enemy less
	print("alive_enemies =", alive_enemies)

	if wave_running and alive_enemies <= 0:
		wave_running = false              # current wave finished
		wave_finished.emit()              # optional: for UI

		# small delay before next wave
		await get_tree().create_timer(2.0).timeout

		start_wave()                      # start the next wave automatically
