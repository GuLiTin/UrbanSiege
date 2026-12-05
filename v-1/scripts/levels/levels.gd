extends Control

# Переменная для хранения выбранного уровня (0 = ничего не выбрано)
var selected_level: int = 0

func _ready() -> void:
	# Если у вас кнопки называются Level1Btn, Level2Btn и т.д., 
	# этот цикл автоматически найдет их и подключит без ручных настроек!
	for btn in get_children():
		if btn is Button and btn.name.begins_with("Level"):
			btn.pressed.connect(_on_level_pressed.bind(btn.name))
	
	# Подключаем кнопку Play (если она есть на этой сцене)
	#if has_node("PlayBtn"):
		#$PlayBtn.pressed.connect(_on_play_pressed)

# Эта функция вызывается при нажатии любой клавиши
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		print("Нажат Esc! Переход в главное меню...")
		_go_to_main_menu()

# Отдельная функция для перехода (чтобы использовать и для кнопки тоже)
func _go_to_main_menu() -> void:
	get_tree().change_scene_to_file("res://scenes/mainMenu.tscn")
	
	
# Когда нажата кнопка уровня
func _on_level_pressed(btn_name: String) -> void:
	# Вытаскиваем цифру из имени кнопки (например, из "Level2Btn" берем "2")
	var num_str = btn_name.replace("Level", "").replace("Btn", "")
	selected_level = int(num_str)
	
	print("Выбран уровень: ", selected_level)
	_highlight_buttons(selected_level)

# Когда нажата кнопка Play
func _on_play_pressed() -> void:
	if selected_level == 0:
		print("Сначала выберите уровень!")
		return
	
	match selected_level:
		1:
			GameManager.next_scene_path = "res://scenes/pers.tscn" # Замените на свой путь
		2:
			GameManager.next_scene_path = "res://scenes/pers.tscn"
		3:
			GameManager.next_scene_path = "res://scenes/pers.tscn"
			
	# Переходим на экран загрузки (GameManager запомнит, что грузить дальше)
	get_tree().change_scene_to_file("res://scenes/Loading.tscn")

# Визуальная подсветка выбранной кнопки
func _highlight_buttons(level_num: int) -> void:
	for btn in get_children():
		if btn is Button and btn.name.begins_with("Level"):
			# Если номер кнопки совпадает с выбранным - красим в серый, иначе в белый
			if btn.name.contains(str(level_num)):
				btn.modulate = Color(0.7, 0.7, 0.7)
			else:
				btn.modulate = Color(1, 1, 1)
