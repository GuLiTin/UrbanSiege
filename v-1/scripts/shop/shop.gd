extends Control

func _on_buy_skin_1_pressed():
	Global.set_skin("res://sprites/pers/skin1/skin1_frames.tres")

func _on_buy_skin_2_pressed():
	Global.set_skin("res://sprites/pers/skin2/skin2_frames.tres")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		# Возвращаемся в главное меню
		get_tree().change_scene_to_file("res://scenes/mainMenu.tscn")
