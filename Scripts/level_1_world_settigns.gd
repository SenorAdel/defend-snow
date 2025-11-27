extends Control

func _ready():
	print("Active camera:", get_viewport().get_camera_2d())
	print("Visible rect:", get_viewport().get_visible_rect().size)
