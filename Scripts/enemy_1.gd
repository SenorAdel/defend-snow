extends CharacterBody2D

signal died                         # WaveManager listens to this

@export var base_max_health: float = 10.0
@export var speed: float = 90.0     # move speed
@export var stop_distance: float = 18.0

var health: float
var base: Node2D                    # target base the mob walks to

func _ready() -> void:
	health = base_max_health

func set_base(target: Node2D) -> void:
	# Spawner calls this after spawn
	base = target
	print("Enemy set_base to:", base)  # DEBUG

func apply_wave_scaling(hp_multiplier: float) -> void:
	base_max_health *= hp_multiplier
	health = base_max_health

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0.0:
		print("Enemy died")            # DEBUG
		died.emit()
		queue_free()

func _physics_process(_delta: float) -> void:
	if base == null:
		velocity = Vector2.ZERO
	else:
		var to_base := base.global_position - global_position
		var dist := to_base.length()

		if dist <= stop_distance:
			velocity = Vector2.ZERO
		else:
			velocity = to_base.normalized() * speed

	move_and_slide()
	print("AI tick: base =", base, " pos =", global_position)
