extends Button

@export var wave_manager: Node

func _ready() -> void:
	pressed.connect(_on_pressed)
	# we don't need to listen to wave_finished anymore
	# waves are started automatically from WaveManager

func _on_pressed() -> void:
	wave_manager.call("start_wave")  # start first wave
	disabled = true                  # never re-enable; waves are automatic now

# optional: if you want to react when the first wave starts
func _on_wave_started() -> void:
	pass

# optional: no need to re-enable here
func _on_wave_finished() -> void:
	pass
