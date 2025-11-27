extends Node

@export var spawner: EnemySpawner
@export var start_mobs := 10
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
	alive_enemies -= 1
	if alive_enemies <= 0:
		wave_running = false
		wave_finished.emit()
