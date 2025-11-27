extends Button

@onready var area := $Area2D

func _ready() -> void:
	area.monitoring = false
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	area.set_deferred("monitoring", true)        # start detecting enemies
	await get_tree().create_timer(5.0).timeout   # active for 5 seconds
	area.set_deferred("monitoring", false)       # then stop

func _on_area_2d_body_entered(body: Node2D) -> void:
	# If this is an enemy, use its normal death logic:
	if body.has_method("take_damage"):
		body.call("take_damage", 999999.0)  # big damage so it dies
	else:
		# Fallback, in case a non-enemy enters the area
		body.queue_free()
