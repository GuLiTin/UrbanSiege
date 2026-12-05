extends Control

func _ready() -> void:
	# Читаем путь, который сохранила кнопка
	var target_scene := GameManager.next_scene_path
	
	if target_scene.is_empty():
		push_error("Путь к сцене не передан!")
		return

	# Запускаем фоновую загрузку
	ResourceLoader.load_threaded_request(target_scene)
	
	while true:
		var status := ResourceLoader.load_threaded_get_status(target_scene)
		
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			var new_scene := ResourceLoader.load_threaded_get(target_scene) as PackedScene
			# Заменяем сцену загрузки на новую сцену
			get_tree().change_scene_to_packed(new_scene)
			break
		elif status == ResourceLoader.THREAD_LOAD_FAILED:
			push_error("Ошибка загрузки сцены")
			break
			
		# Здесь await безопасен, так как мы всё ещё в сцене Loading
		await get_tree().process_frame
