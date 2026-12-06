extends CharacterBody2D

@export var speed: float = 200.0
@export var run_speed: float = 300.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera: Camera2D = $Camera2D # Убедитесь, что камера есть в сцене!
@onready var fade_rect: ColorRect = $CanvasLayer/ColorRect

# --- ПЕРЕМЕННЫЕ СОСТОЯНИЯ ---
var is_hidden: bool = false
var nearby_closet: Node2D = null
var position_before_hide: Vector2

func _ready() -> void:
	var frames_path = Global.current_skin_path
	var new_frames = load(frames_path)
	connect_all_closets()
	
	if new_frames:
		animated_sprite.sprite_frames = new_frames
		if animated_sprite.sprite_frames.has_animation("Default"):
			animated_sprite.play("Default")
		elif animated_sprite.sprite_frames.has_animation("idle"):
			animated_sprite.play("idle")
		else:
			var anim_names = animated_sprite.sprite_frames.get_animation_names()
			if anim_names.size() > 0:
				animated_sprite.play(anim_names[0])
				


func connect_all_closets() -> void:
	var root = get_parent()

	# Ищем все узлы, содержащие InteractionZone
	var all_nodes = root.find_children("*", "Node2D", true, false)

	var count = 0

	for closet in all_nodes:
		if closet.has_node("InteractionZone"):
			var zone = closet.get_node("InteractionZone")

			# Проверяем, не подключены ли сигналы ранее
			if not zone.body_entered.is_connected(_on_interaction_zone_body_entered.bind(closet)):
				zone.body_entered.connect(
					_on_interaction_zone_body_entered.bind(closet)
				)

			if not zone.body_exited.is_connected(_on_interaction_zone_body_exited.bind(closet)):
				zone.body_exited.connect(
					_on_interaction_zone_body_exited.bind(closet)
				)

			count += 1
			print("Подключен шкаф: ", closet.name)

	print("Всего подключено шкафов: ", count)


func _physics_process(_delta: float) -> void:
	# Если мы спрятаны, мы не двигаемся
	if is_hidden:
		velocity = Vector2.ZERO
		return

	# Движение
	var direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var current_speed: float = run_speed if Input.is_action_pressed("run") else speed
	
	velocity = direction * current_speed
	move_and_slide()
	
	_update_animation(direction)

func _update_animation(direction: Vector2) -> void:
	if is_hidden: return

	if direction == Vector2.ZERO:
		if animated_sprite.sprite_frames.has_animation("Default"):
			animated_sprite.play("Default")
		elif animated_sprite.sprite_frames.has_animation("idle"):
			animated_sprite.play("idle")
	else:
		if animated_sprite.sprite_frames.has_animation("Walk"):
			animated_sprite.play("Walk")
		else:
			if animated_sprite.sprite_frames.has_animation("Default"):
				animated_sprite.play("Default")
			elif animated_sprite.sprite_frames.has_animation("idle"):
				animated_sprite.play("idle")

	if direction.x != 0:
		animated_sprite.flip_h = direction.x < 0

func _unhandled_input(event: InputEvent) -> void:
	# Выход в главное меню
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/mainMenu.tscn")
		return
	
	# Логика нажатия на E (interact)
	if event.is_action_pressed("interact"):
		if is_hidden:
			_exit_closet()       # Если мы в шкафу — выходим
		elif nearby_closet != null:
			_enter_closet()      # Если мы не в шкафу, но стоим рядом — входим

# Функция входа в шкаф

func _enter_closet() -> void:
	if nearby_closet == null:
		return

	# Получаем маркеры конкретного шкафа
	var hide_point = nearby_closet.get_node_or_null("HidePoint")
	var camera_point = nearby_closet.get_node_or_null("CameraPoint")

	# Проверяем наличие маркеров
	if hide_point == null or camera_point == null:
		push_error("В шкафу " + nearby_closet.name + " отсутствуют маркеры!")
		return

	is_hidden = true
	position_before_hide = global_position

	velocity = Vector2.ZERO
	animated_sprite.visible = false
	$CollisionShape2D.set_deferred("disabled", true)

	# Затемнение
	var tween_in = create_tween()
	tween_in.tween_property(
		fade_rect,
		"modulate:a",
		0.7,
		0.3
	)

	# Перемещаем персонажа внутрь шкафа
	global_position = hide_point.global_position

	# Перемещаем камеру к шкафу
	camera.global_position = camera_point.global_position
	camera.reset_smoothing()
	camera.make_current()

	print("Персонаж спрятался в: ", nearby_closet.name)

	
	

func _exit_closet() -> void:
	is_hidden = false
	animated_sprite.visible = true
	$CollisionShape2D.set_deferred("disabled", false)
	
	# --- ОСВЕТЛЕНИЕ ЭКРАНА ---
	var tween_out = create_tween()
	# Плавно возвращаем прозрачность на 0
	tween_out.tween_property(fade_rect, "modulate:a", 0.0, 0.3)
	# -------------------------
	
	# Возвращаем игрока и камеру
	global_position = position_before_hide
	camera.reparent(self)
	camera.position = Vector2.ZERO
	camera.reset_smoothing()

# --- СИГНАЛЫ (Эти функции создались после Шага 3) ---
func _on_interaction_zone_body_entered(
	body: Node2D,
	closet: Node2D
) -> void:
	print("ЗОНА ОБНАРУЖИЛА ОБЪЕКТ: ", body.name)

	if body == self:
		nearby_closet = closet
		print("ИГРОК ВОШЁЛ В ШКАФ: ", closet.name)


func _on_interaction_zone_body_exited(
	body: Node2D,
	closet: Node2D
) -> void:
	print("ОБЪЕКТ ПОКИНУЛ ЗОНУ: ", body.name)

	if body == self and nearby_closet == closet and not is_hidden:
		nearby_closet = null
		print("ИГРОК ВЫШЕЛ ИЗ ШКАФА")
