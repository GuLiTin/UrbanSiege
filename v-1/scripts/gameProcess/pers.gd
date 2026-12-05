extends CharacterBody2D

@export var speed: float = 200.0 # Скорость передвижения

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	var frames_path = Global.current_skin_path
	var new_frames = load(frames_path)
	
	if new_frames:
		animated_sprite.sprite_frames = new_frames
		print("Скин загружен: ", frames_path)
		
		# ПРИНУДИТЕЛЬНО ЗАПУСКАЕМ АНИМАЦИЮ ПО УМОЛЧАНИЮ
		if animated_sprite.sprite_frames.has_animation("Default"):
			animated_sprite.play("Default")
		elif animated_sprite.sprite_frames.has_animation("idle"):
			animated_sprite.play("idle")
		else:
			# Если названия другие, берем первую попавшуюся анимацию из набора
			var anim_names = animated_sprite.sprite_frames.get_animation_names()
			if anim_names.size() > 0:
				animated_sprite.play(anim_names[0])
	else:
		print("Ошибка загрузки скина: ", frames_path)

func _physics_process(_delta: float) -> void:
	# Получаем вектор направления от клавиш (WASD или стрелки)
	var direction: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	# Устанавливаем скорость
	velocity = direction * speed
	
	# Двигаем персонажа
	move_and_slide()
	
	# Управление анимацией
	_update_animation(direction)

func _update_animation(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		# Персонаж стоит на месте
		if animated_sprite.sprite_frames.has_animation("Default"):
			animated_sprite.play("Default")
		elif animated_sprite.sprite_frames.has_animation("idle"):
			animated_sprite.play("idle") # На случай, если анимация покоя называется idle
	else:
		# Персонаж двигается — можно добавить анимацию "walk", если она есть
		if animated_sprite.sprite_frames.has_animation("Walk"):
			animated_sprite.play("Walk")
		else:
			# Если анимации ходьбы нет, играем дефолтную
			if animated_sprite.sprite_frames.has_animation("Default"):
				animated_sprite.play("Default")
			elif animated_sprite.sprite_frames.has_animation("idle"):
				animated_sprite.play("idle")

	# Поворот спрайта в сторону движения (по горизонтали)
	if direction.x != 0:
		animated_sprite.flip_h = direction.x < 0
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		# Возвращаемся в главное меню
		get_tree().change_scene_to_file("res://scenes/mainMenu.tscn")
