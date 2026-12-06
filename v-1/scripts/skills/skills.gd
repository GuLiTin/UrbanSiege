extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		print("Нажат Esc! Переход в главное меню...")
		_go_to_main_menu()

# Отдельная функция для перехода (чтобы использовать и для кнопки тоже)
func _go_to_main_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/mainMenu.tscn")
