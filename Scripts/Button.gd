extends Button

@export var wave_manager: Node

func _ready() -> void:
	pressed.connect(_on_pressed)

	# (1) Disable when wave starts, enable when wave ends
	wave_manager.connect("wave_started", Callable(self, "_on_wave_started"))
	wave_manager.connect("wave_finished", Callable(self, "_on_wave_finished"))

func _on_pressed() -> void:
	# (2) Start wave
	wave_manager.call("start_wave")

func _on_wave_started() -> void:
	# (3) Can't stop wave once started
	disabled = true

func _on_wave_finished() -> void:
	# (4) Player can start next wave now
	disabled = false
